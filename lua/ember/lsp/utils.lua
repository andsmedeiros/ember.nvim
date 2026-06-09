local function readFile(filePath)
	local file = io.open(filePath, "r")

	if not file then
		return nil
	end

	local contents = file:read("*all")

	file:close()

	return contents
end

local function read_nearest_ts_config(root_dir)
	local configNames = { "tsconfig.json", "jsconfig.json" }
	local rootDir = vim.fs.root(root_dir or 0, configNames)

	if not rootDir then
		return nil
	end

	local manifest = readFile(rootDir .. "/package.json")
	local configPath = vim.fs.find(configNames, { path = rootDir })[1]
	local contents = readFile(configPath)

	if not contents then
		return nil
	end

	if not manifest then
		return nil
	end

	-- BUG:
	--   this does not follow "extends" or global tsconfigs if a "one tsconfig.json"
	--   is used.
	local isGlintV1 = string.find(contents, '"glint"')
	local hasGlintPlugin = string.find(manifest, "@glint/ember%-tsc")

	return {
		isGlintV1 = not not isGlintV1,
		isGlintV2 = not not hasGlintPlugin,
		rootDir = rootDir,
	}
end

-- See:
-- :help lspconfig
-- search for ROOT DIRECTORY DETECTION
local function is_glint_project(bufnr, onDir)
	local result = read_nearest_ts_config()

	if not result then
		return nil
	end

	if result.isGlintV2 then
		return nil
	end

	if not result.isGlintV1 then
		return nil
	end

	onDir(result.rootDir)
end

local function is_ts_project(bufnr, onDir)
	local result = read_nearest_ts_config()

	if not result then
		return nil
	end

	if result.isGlintV2 then
		return onDir(result.rootDir)
	end

	if result.isGlintV1 then
		return nil
	end

	return onDir(result.rootDir)
end

return {
	is_glint_v1_project = is_glint_project,
	is_ts_project = is_ts_project,
	read_nearest_ts_config = read_nearest_ts_config,
}
