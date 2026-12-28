# Edit an object as YAML in $EDITOR and return the result.
# From http://rubyforge.org/snippet/detail.php?type=snippet&id=22

require 'yaml'
require 'tempfile'

def aorta(obj)
  Tempfile.create(['aorta', '.yml']) do |file|
    file.write(obj.to_yaml)
    file.close
    system("#{ENV['EDITOR'] || 'vi'} #{file.path}")
    # unsafe_load, because it's your own object: plain load refuses most classes.
    YAML.unsafe_load(File.read(file.path))
  end
end
