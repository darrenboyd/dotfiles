# From http://github.com/mislav/dotfiles/tree/master/railsrc

def sql(query)
  ActiveRecord::Base.connection.select_all(query)
end

def sql_bench(query, runs = 10)
  puts
  puts sql("EXPLAIN ANALYZE VERBOSE #{query}").map(&:values).flatten.join("\n")
  puts
  puts "#{runs} runs in"
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  runs.times { sql(query) }
  runs_time = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
  puts "  #{runs_time}"
end