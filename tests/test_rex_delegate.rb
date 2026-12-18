# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'tmpdir'

# Drives the script against a fake rex that records its arguments.
class RexDelegateTest < Minitest::Test
  SCRIPT = File.expand_path('../skills/rex-delegate/scripts/rex-delegate', __dir__)
  FAKE_REX = <<~RUBY
    #!#{RbConfig.ruby}
    require 'json'
    calls = ENV.fetch('CALLS')
    case ARGV.first
    when 'run', 'split'
      File.write(calls, JSON.generate(ARGV) + "\\n", mode: 'a')
      puts JSON.generate(block_ids: ["block:\#{File.readlines(calls).size}"])
    when 'capture'
      history = File.readlines(calls).map { |line| JSON.parse(line) }
      enters = history.count { |call| call.first == 'send-key' }
      abort 'capture failed' if ENV['FAIL_CAPTURE'] && enters.positive?
      exit if ENV['HIDE_PROMPT']
      puts history.reverse.find { |call| call.first == 'send' }.last.split
      puts 'working' if enters >= Integer(ENV.fetch('ACCEPT_AFTER', '1'))
    when 'block'
      path = File.join(ENV.fetch('PROCESSES'), ARGV[3])
      exit 1 unless File.exist?(path)
      print File.read(path)
    else
      File.write(calls, JSON.generate(ARGV) + "\\n", mode: 'a')
    end
  RUBY

  def setup
    @dir = File.realpath(Dir.mktmpdir)
    bin = File.join(@dir, 'bin')
    FileUtils.mkdir_p([bin, File.join(@dir, 'processes')])
    File.write(File.join(bin, 'rex'), FAKE_REX)
    %w[claude codex].each { |agent| File.write(File.join(bin, agent), '') }
    FileUtils.chmod('+x', Dir[File.join(bin, '*')])
    @env = {
      'PATH' => "#{bin}:#{ENV.fetch('PATH')}", 'REX_BLOCK' => 'block:self',
      'CALLS' => File.join(@dir, 'calls'), 'PROCESSES' => File.join(@dir, 'processes'),
      'REX_DELEGATE_SUBMIT_WAIT' => '0', 'REX_DELEGATE_SUBMIT_PAUSE' => '0',
      'REX_DELEGATE_DIR' => File.join(@dir, 'runs'), 'REX_DELEGATE_POLL' => '0', 'REX_DELEGATE_SETTLE' => '0'
    }
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def delegate(*args, stdin: '', env: {})
    out, err, status = Open3.capture3(@env.merge(env), RbConfig.ruby, SCRIPT, *args, stdin_data: stdin)
    [out.chomp, status.exitstatus, err]
  end

  def spawn!(*args, stdin: 'Do the task.')
    run, status, err = delegate('spawn', *args, stdin: stdin)
    assert_equal 0, status, err
    run
  end

  def calls
    File.readlines(@env['CALLS']).map { |line| JSON.parse(line) }
  end

  def pane(block, process)
    path = File.join(@env['PROCESSES'], block)
    process ? File.write(path, JSON.generate(process)) : FileUtils.rm_f(path)
  end

  def bin(agent)
    File.join(@dir, 'bin', agent)
  end

  def test_spawn_starts_claude_beside_the_caller_with_rules_for_the_run
    brief = File.join(@dir, 'brief.md')
    File.write(brief, "Review the change.\n")
    run = spawn!('--agent', 'claude', '--label', 'my review', '--cwd', '/work', brief, '--', '--model', 'opus')

    assert_equal "Review the change.\n", File.read(File.join(run, 'brief.md'))
    assert_equal({ 'block' => 'block:1', 'parent' => 'block:self', 'agent' => 'claude', 'layout' => 'split' },
                 JSON.parse(File.read(File.join(run, 'run.json'))))
    *rex_args, settings, separator, kickoff = calls.first
    assert_equal ['split', '-b', 'block:self', '--split=right', '-c', '/work', '--label', 'my review',
                  '--focus=false', '--keep-open', '--json', '--', bin('claude'), '--model', 'opus', '--settings'],
                 rex_args
    assert_equal ["Read(/#{run}/**)", "Edit(/#{run}/**)"], JSON.parse(settings).dig('permissions', 'allow')
    assert_equal '--', separator
    assert_includes kickoff, "#{run}/brief.md"
    assert_includes kickoff, "#{run}/report.md"
  end

  def test_spawn_stacks_later_panes_below_the_newest_open_one
    spawn!('--agent', 'claude')
    pane('block:1', last_exit: nil)
    spawn!('--agent', 'claude')
    pane('block:2', last_exit: nil)
    pane('block:1', nil)
    spawn!('--agent', 'claude')
    pane('block:2', nil)
    spawn!('--agent', 'claude')

    assert_equal [%w[block:self --split=right], %w[block:1 --split=below], %w[block:2 --split=below],
                  %w[block:self --split=right]], calls.map { |call| call[2..3] }
  end

  def test_spawn_can_open_codex_in_a_tab
    run = spawn!('--agent', 'codex', '--tab', '--', '-m', 'some-model', stdin: "Find the bug.\n")

    assert_equal "Find the bug.\n", File.read(File.join(run, 'brief.md'))
    assert_equal ['run', '-c', Dir.pwd, '--label', 'codex', '--focus=false', '--keep-open', '--json', '--',
                  bin('codex'), '--no-daemon', '--add-dir', run, '-m', 'some-model'], calls.first[0...-1]
  end

  def test_spawn_refuses_to_start_without_a_pane_an_agent_or_a_brief
    assert_equal 1, delegate('spawn', '--agent', 'claude', stdin: 'x', env: { 'REX_BLOCK' => nil })[1]
    assert_equal 1, delegate('spawn', '--agent', 'no-such-agent', stdin: 'x')[1]
    assert_equal 1, delegate('spawn', '--agent', 'claude', stdin: " \n")[1]
    assert_equal 1, delegate('spawn', stdin: 'x')[1]
    refute File.exist?(@env['CALLS'])
  end

  def test_wait_tells_working_finished_and_dead_agents_apart
    working = spawn!('--agent', 'claude', '--tab')
    finished = spawn!('--agent', 'claude', '--tab')
    dead = spawn!('--agent', 'claude', '--tab')
    pane('block:1', last_exit: nil)
    pane('block:3', last_exit: { code: 1 })
    File.write(File.join(finished, 'report.md'), 'Looks good.')

    assert_equal ["running #{working}\ndone #{finished}/report.md", 2],
                 delegate('wait', '--for', '0', working, finished)[0..1]
    assert_equal ["done #{finished}/report.md\nexited #{dead}", 1], delegate('wait', finished, dead)[0..1]
    pane('block:3', nil)
    assert_equal ["exited #{dead}", 1], delegate('wait', dead)[0..1]
    assert_equal ["done #{finished}/report.md", 0], delegate('wait', finished)[0..1]
    assert_equal 1, delegate('wait', @dir)[1]
  end

  def test_send_keeps_the_earlier_report_and_asks_for_a_new_one
    run = spawn!('--agent', 'claude')
    File.write(File.join(run, 'report.md'), 'Looks good.')
    _, status, err = delegate('send', run, stdin: "Check the tests too.\n")

    assert_equal 0, status, err
    assert_equal "Check the tests too.\n", File.read(File.join(run, 'message-1.md'))
    assert_equal 'Looks good.', File.read(File.join(run, 'report-1.md'))
    refute File.exist?(File.join(run, 'report.md'))
    assert_equal [['send', '-b', 'block:1', "Read #{run}/message-1.md and do what it asks. " \
                                            "Then write your full report to #{run}/report.md."],
                  ['send-key', '-b', 'block:1', 'enter']], calls.drop(1)
  end

  def test_send_retries_a_dropped_enter
    run = spawn!('--agent', 'codex')
    _, status, err = delegate('send', run, stdin: 'Retry', env: { 'ACCEPT_AFTER' => '2' })
    assert_equal 0, status, err
    assert_equal 2, calls.count { |call| call.first == 'send-key' }
  end

  def test_send_stops_after_three_attempts
    run = spawn!('--agent', 'codex')
    _, status, err = delegate('send', run, stdin: 'Retry', env: { 'ACCEPT_AFTER' => '4' })
    assert_equal 1, status
    assert_includes err, 'unsent'
    assert_equal 3, calls.count { |call| call.first == 'send-key' }
  end

  def test_send_requires_a_visible_prompt
    run = spawn!('--agent', 'codex')
    _, status, err = delegate('send', run, stdin: 'Retry', env: { 'HIDE_PROMPT' => '1' })
    assert_equal 1, status
    assert_includes err, 'prompt not visible'
    refute calls.any? { |call| call.first == 'send-key' }
  end

  def test_send_reports_capture_failure_after_enter
    run = spawn!('--agent', 'codex')
    _, status, err = delegate('send', run, stdin: 'Retry', env: { 'FAIL_CAPTURE' => '1' })
    assert_equal 1, status
    assert_includes err, 'capture failed'
    assert_equal 1, calls.count { |call| call.first == 'send-key' }
  end
end
