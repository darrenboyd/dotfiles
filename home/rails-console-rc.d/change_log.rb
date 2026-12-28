# From http://github.com/ryanb/dotfiles/tree/master/railsrc
def active_record_log(stream)
  ActiveRecord::Base.logger = Logger.new(stream)
  ActiveRecord::Base.connection_handler.clear_all_connections!
  nil
end

def sql_on
  active_record_log(STDOUT)
end

def sql_off
  active_record_log(nil)
end

# sql_on
