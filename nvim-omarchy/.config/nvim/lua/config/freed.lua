-- Helpers to strip LazyVim's sub-mappings from the <leader> groups listed in
-- vim.g.freed_leader_groups (see config/options.lua). Without this, our own
-- single-key mapping (e.g. <leader>w = save) would wait 'timeoutlen' for a
-- possible second key.
local M = {}

local function normalize(lhs)
  lhs = lhs:gsub("^<[lL]eader>", " "):gsub("^<[sS]pace>", " ")
  return lhs
end

---@param lhs string mapping lhs, either "<leader>xy" or with the leader already expanded to " "
---@return boolean true if lhs is a LazyVim sub-mapping in a freed group
function M.is_freed(lhs)
  lhs = normalize(lhs)
  if lhs:sub(1, 1) ~= " " or #lhs < 3 then
    return false
  end
  local rest = lhs:sub(2)
  for _, keep in ipairs(vim.g.kept_leader_maps or {}) do
    if rest == keep then
      return false
    end
  end
  for _, group in ipairs(vim.g.freed_leader_groups or {}) do
    if rest:sub(1, #group) == group then
      return true
    end
  end
  return false
end

---Filter a lazy.nvim keys list.
---@param keys table
function M.filter_keys(keys)
  return vim.tbl_filter(function(k)
    local lhs = type(k) == "table" and k[1] or k
    return type(lhs) ~= "string" or not M.is_freed(lhs)
  end, keys or {})
end

---Delete global mappings in freed groups (LazyVim's config/keymaps.lua sets them directly).
function M.del_global_maps()
  for _, mode in ipairs({ "n", "x", "v", "o", "s" }) do
    for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
      if M.is_freed(map.lhs) then
        pcall(vim.keymap.del, mode, map.lhs)
      end
    end
  end
end

return M
