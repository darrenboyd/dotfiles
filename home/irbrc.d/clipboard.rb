case RUBY_PLATFORM
when /darwin/ 
  def copy(str)
    IO.popen('pbcopy', 'w') { |f| f << str.to_s }
    str.to_s # return what we actually copied
  end

  def paste
    `pbpaste`
  end

when /linux/
  def copy(str)
    command = ENV['WAYLAND_DISPLAY'] ? 'wl-copy' : 'xsel --clipboard --input'
    IO.popen(command, 'w') { |f| f << str.to_s }
    str.to_s # return what we actually copied
  end

  def paste
    ENV['WAYLAND_DISPLAY'] ? `wl-paste --no-newline` : `xsel --clipboard --output`
  end
end

def eval_paste
  eval(paste)
end

