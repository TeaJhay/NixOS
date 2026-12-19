local M = {}

local get_cwd = ya.sync(function()
  return tostring(cx.active.current.cwd)
end)

function M:entry(job)
  local channel = job.args[1] or "files"
  local reveal_text = job.args[2] == "reveal"
  ya.emit("escape", { visual = true })
  local cwd = get_cwd()

  -- Mode A: take over the terminal (for plain `tv text`)
  -- Output is not redirected, so tv can launch nvim itself
  if channel == "text" and not reveal_text then
    local permit = ui.hide()
    local child, err =
      Command("tv"):arg(channel):cwd(cwd):stdin(Command.INHERIT):stdout(Command.INHERIT):stderr(Command.INHERIT):spawn()

    if child then
      child:wait()
    else
      ya.notify({ title = "TV Error", content = "Failed to start: " .. tostring(err), level = "error" })
    end
    permit:drop()
    return
  end

  -- Mode B: picker mode (tv files / dirs / text reveal)
  -- Capture the output so Yazi can jump to the result
  local tmp_file = os.tmpname()
  local permit = ui.hide()
  local child = Command("sh")
    :arg("-c")
    :arg(string.format("tv %s > %q", channel, tmp_file))
    :cwd(cwd)
    :stdin(Command.INHERIT)
    :stdout(Command.INHERIT)
    :stderr(Command.INHERIT)
    :spawn()

  if child then
    child:wait()
  end
  permit:drop()

  -- Read the result and reveal it in Yazi
  local f = io.open(tmp_file, "r")
  if f then
    local line = f:read("*all")
    f:close()
    os.remove(tmp_file)

    -- First result only
    line = line:match("^[^\r\n]*")
    -- Text results look like path:line:col:text, keep just the path
    if channel == "text" then
      line = line:match("^([^:]+)") or ""
    end

    if line ~= "" then
      local target = Url(line)
      if not target.is_absolute then
        target = Url(cwd):join(line)
      end
      ya.emit("reveal", { target })
    end
  end
end

return M
