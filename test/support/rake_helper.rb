require "rake"

module RakeHelper
  def run_task(name, env: {})
    Rails.application.load_tasks unless Rake::Task.task_defined?(name)
    original = ENV.to_h.slice(*env.keys)
    ENV.update(env)
    Rake::Task[name].reenable
    Rake::Task[name].invoke
  ensure
    env.each_key { |key| ENV[key] = original[key] }
  end
end
