-- xmake day [generate | run | test] [day] [input]

task("day")
    set_category("action")
    set_menu {
        usage = "xmake day <action> [day] [input]",
        description = "Advent Of Code Odin helpers.",
        options = {
            { nil, "action", "v", nil, "generate | run | test" },
            { nil, "day", "v", nil, "day number (1-25)" },
            { nil, "input", "v", nil, "Alternative input file." },
        }
    }
    on_run(function ()
        import("core.base.option")
        local json = import("core.base.json")

        local DAYS_DIR = "days"
        local INPUTS_DIR = "inputs"
        local BUILD_DIR = "build"
        local TEMPLATES_DIR = "templates"
        local TEMPLATE = path.join(TEMPLATES_DIR, "day.odin")
        local OLS_CONFIG = "ols.json"
        local OLS_SCHEMA = "https://raw.githubusercontent.com/DanielGavin/ols/master/misc/ols.schema.json"
        local MIN_DAY = 1
        local MAX_DAY = 25

        -- -------------------------------------------------------------------
        -- helpers
        -- -------------------------------------------------------------------

        local function root(...)
            return path.join(os.projectdir(), ...)
        end

        local function day_source(day)
            return root(DAYS_DIR, string.format("%d.odin", day))
        end

        local function day_input(day, suffix)
            return root(INPUTS_DIR, string.format("%d%s.txt", day, suffix or ""))
        end

        local function day_binary(day)
            local name = string.format("day_%d", day)
            if os.host() == "windows" then
                name = name .. ".exe"
            end
            return root(BUILD_DIR, name)
        end

        local function parse_day(value)
            if not value then
                raise("missing day number (1-25)")
            end
            local day = tonumber(value)
            if not day or day ~= math.floor(day) or day < MIN_DAY or day > MAX_DAY then
                raise("invalid day '%s' (expected a whole number from %d to %d)",
                      tostring(value), MIN_DAY, MAX_DAY)
            end
            return day
        end

        local function day_numbers()
            local days = { }
            for _, file in ipairs(os.files(path.join(root(DAYS_DIR), "*.odin"))) do
                local day = tonumber(path.basename(file))
                if day and day == math.floor(day) then
                    table.insert(days, day)
                end
            end
            table.sort(days)
            return days
        end

        -- OLS treats a directory as one package, but each day file has its own
        -- `package day_N`. Listing files makes it check each one with `-file`.
        local function sync_lsp()
            local file = root(OLS_CONFIG)
            local config = { }
            if os.isfile(file) then
                local loaded = json.loadfile(file)
                if type(loaded) == "table" then
                    config = loaded
                end
            end

            config["$schema"] = config["$schema"] or OLS_SCHEMA
            config.profile = config.profile or "default"
            if type(config.profiles) ~= "table" then
                config.profiles = { }
            end

            local profile
            for _, candidate in ipairs(config.profiles) do
                if candidate.name == config.profile then
                    profile = candidate
                    break
                end
            end
            if not profile then
                profile = { name = config.profile }
                table.insert(config.profiles, profile)
            end

            local paths = { }
            if type(profile.checker_path) == "table" then
                for _, item in ipairs(profile.checker_path) do
                    local normalized = tostring(item):gsub("\\", "/")
                    if not normalized:match("days/%d+%.odin$") then
                        table.insert(paths, item)
                    end
                end
            end
            for _, day in ipairs(day_numbers()) do
                table.insert(paths, string.format("%s/%d.odin", DAYS_DIR, day))
            end
            profile.checker_path = paths

            -- Keep the template out of workspace symbol searches.
            local excludes = { }
            if type(profile.exclude_path) == "table" then
                for _, item in ipairs(profile.exclude_path) do
                    table.insert(excludes, item)
                end
            end
            local has_templates = false
            for _, item in ipairs(excludes) do
                local normalized = tostring(item):gsub("\\", "/"):gsub("/+$", "")
                if normalized == TEMPLATES_DIR then
                    has_templates = true
                end
            end
            if not has_templates then
                table.insert(excludes, TEMPLATES_DIR)
            end
            profile.exclude_path = excludes

            local encoded = json.encode(config, { pretty = true }):gsub("\\/", "/")
            io.writefile(file, encoded)
        end

        local function generate(day)
            local target = day_source(day)
            if os.isfile(target) then
                raise("days/%d.odin already exists", day)
            end

            local content = io.readfile(root(TEMPLATE))
            content = content:gsub("{{DAY}}", tostring(day))

            os.mkdir(root(DAYS_DIR))
            os.mkdir(root(INPUTS_DIR))
            io.writefile(target, content)

            for _, file in ipairs({ day_input(day), day_input(day, "_test") }) do
                if not os.isfile(file) then
                    io.writefile(file, "")
                end
            end

            print(string.format("created days/%d.odin", day))
            print(string.format("input:     inputs/%d.txt       (paste the puzzle input here)", day))
            print(string.format("test:      inputs/%d_test.txt  (optional sample input)", day))
            print(string.format("run with:  xmake day run %d", day))

            sync_lsp()
            print("updated ols.json")
        end

        local function build(day)
            local source = day_source(day)
            if not os.isfile(source) then
                raise("days/%d.odin does not exist; run `xmake day generate %d` first", day, day)
            end

            local binary = day_binary(day)
            os.mkdir(root(BUILD_DIR))

            print(string.format("building days/%d.odin", day))
            local start = os.mclock()
            local argv = { "build", source, "-file", "-out:" .. binary, "-o:speed" }
            if os.execv("odin", argv, { curdir = os.projectdir() }) ~= 0 then
                raise("odin failed to build day %d", day)
            end
            return binary, (os.mclock() - start) / 1000
        end

        local function run(day, input_path)
            local binary, build_time = build(day)

            local display = path.relative(input_path, os.projectdir())
            print(string.format("running day %d on %s", day, display))

            local start = os.mclock()
            if os.execv(binary, { }, { stdin = input_path, curdir = os.projectdir() }) ~= 0 then
                raise("day %d exited with a non-zero status", day)
            end
            local run_time = (os.mclock() - start) / 1000

            print(string.format("total: %.3fs (build %.3fs, run %.3fs)",
                build_time + run_time, build_time, run_time))
        end

        local function usage()
            print("usage: xmake day <action> [day] [input]")
            print("")
            print("  xmake day generate 5         create days/5.odin from templates/day.odin")
            print("  xmake day run 5              build and run on inputs/5.txt (both parts)")
            print("  xmake day run 5 other.txt    run on another input file")
            print("  xmake day test 5             build and run on inputs/5_test.txt")
        end

        -- -------------------------------------------------------------------
        -- dispatch
        -- -------------------------------------------------------------------

        local action = option.get("action")
        if not action or action == "help" then
            usage()
            return
        end

        if action == "generate" then
            generate(parse_day(option.get("day")))
        elseif action == "run" or action == "test" then
            local day = parse_day(option.get("day"))

            local input_path

            if option.get("input") then
                input_path = option.get("input")
            end

            if input_path and not path.is_absolute(input_path) then
                input_path = root(input_path)
            end
            input_path = input_path or day_input(day, action == "test" and "_test" or nil)

            if not os.isfile(input_path) then
                raise("input file not found: %s", path.relative(input_path, os.projectdir()))
            end

            run(day, input_path)
        else
            raise("unknown action '%s'", action)
        end
    end)
