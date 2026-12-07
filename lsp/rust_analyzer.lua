-- https://rust-analyzer.github.io/

--- Resolve the path to a Rust library.
---
---@param name string
---@return string?
local function library_root_dir(name)
  local cargo_home = vim.env.CARGO_HOME or vim.fs.normalize('~/.cargo')
  local registry = vim.fs.joinpath(cargo_home, 'registry', 'src')
  local git_registry = vim.fs.joinpath(cargo_home, 'git', 'checkouts')

  local rustup_home = vim.env.RUSTUP_HOME or vim.fs.normalize('~/.rustup')
  local toolchains = vim.fs.joinpath(rustup_home, 'toolchains')

  for _, path in ipairs({ toolchains, registry, git_registry }) do
    if vim.fs.relpath(path, name) then
      local newest
      for _, client in ipairs(vim.lsp.get_clients({ name = 'rust_analyzer' })) do
        if client.root_dir and (not newest or client.id > newest.id) then
          newest = client
        end
      end
      return newest and newest.root_dir
    end
  end

  return nil
end

--- Resolve the workspace root folder for a Rust project, asynchronously.
---
--- Falls back to the manifest's directory if Cargo fails.
---
---@param manifest_path string Path to a Cargo.toml file in the workspace.
---@param on_root fun(root: string)
local function cargo_locate_project(manifest_path, on_root)
  local function fallback(err)
    vim.notify('`cargo locate-project` failed: ' .. tostring(err), vim.log.levels.WARN)
    on_root(vim.fs.dirname(manifest_path))
  end

  local ok, err = pcall(
    vim.system,
    {
      'cargo',
      'locate-project',
      '--workspace',
      '--message-format',
      'plain',
      '--frozen',
      '--manifest-path',
      manifest_path,
    },
    { text = true },
    vim.schedule_wrap(function(obj)
      if obj.code ~= 0 or obj.signal ~= 0 then
        return fallback(
          ('exit code %d, signal %d: %s'):format(obj.code, obj.signal, obj.stderr or '')
        )
      end
      on_root(vim.fs.dirname(vim.trim(obj.stdout)))
    end)
  )
  if not ok then
    fallback(err)
  end
end

---@type vim.lsp.Config
return {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    local library = library_root_dir(name)
    if library then
      return on_dir(library)
    end

    local match = vim.fs.root(bufnr, 'Cargo.toml')
    if not match or vim.fn.executable('cargo') == 0 then
      return on_dir(match)
    end

    cargo_locate_project(vim.fs.joinpath(match, 'Cargo.toml'), on_dir)
  end,
  settings = {
    ['rust-analyzer'] = {
      check = {
        command = 'clippy',
      },
      cargo = {
        features = 'all',
      },
      completion = {
        postfix = { enable = false },
      },
    },
  },
  before_init = function(params, config)
    -- https://rust-analyzer.github.io/book/contributing/lsp-extensions.html#configuration-in-initializationoptions
    if config.settings and config.settings['rust-analyzer'] then
      params.initializationOptions = config.settings['rust-analyzer']
    end
  end,
}
