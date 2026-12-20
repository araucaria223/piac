local lfs = require("lfs")

local function collect_files(dir, file_list)
    file_list = file_list or {}
    
    for entry in lfs.dir(dir) do
        if entry:sub(1, 1) ~= "." then
            local full_path = dir .. "/" .. entry
            local mode = lfs.attributes(full_path, "mode")
            
            if mode then
                if mode == "directory" then
                    collect_files(full_path, file_list)
                elseif mode == "file" then
                    table.insert(file_list, full_path)
                end
            end
        end
    end
    
    return file_list
end


local function pick_random_logo()
    local source = debug.getinfo(1, "S").source
    local config_dir = source:match("^@(.*)/") or "."
    local logos_dir = config_dir .. "/logos"
    local files = collect_files (logos_dir)

    if #files > 0 then
        local chosen = files[math.random(#files)]
        return "./logos/" .. chosen:sub(#logos_dir + 2)
    end
end

local chosen_logo = pick_random_logo()
if chosen_logo then
    art = {
        source = chosen_logo
    }
end

column_padding = 2

function fetch()
  return {
    columns = {
      art.out,
      {
        color.red(user.name .. "@" .. host.name),
        color.yellow("os:"),
        color.green("kernel:"),
        color.cyan("cpu:"),
        color.blue("gpu:"),
        color.magenta("ram:"),
      },
      {
        "",
        string.lower(os.name),
        string.lower(kernel.sysname).." "..kernel.release,
        string.lower(cpu.name),
        string.lower(gpu.name),
        string.format("%.1fGB/%.1fGB (%.1f%%)", memory.used_gb, memory.total_gb, memory.percent)
      }
    }
  }
end
