-- Nunjucks (.njk) support. Nunjucks is close enough to Jinja for the jinja
-- parser; after/queries/jinja/injections.scm highlights the HTML and YAML
-- frontmatter around the template tags, using the directive below.
local M = {}

function M.setup()
  vim.filetype.add({ extension = { njk = "njk" } })
  vim.treesitter.language.register("jinja", "njk")

  -- Narrow an injection to the YAML between the opening and closing `---`
  -- lines. Searches the whole source, since `{{ }}` inside frontmatter splits
  -- it across several nodes.
  vim.treesitter.query.add_directive("frontmatter-range!", function(match, _, source, pred, metadata)
    local id = pred[2]
    local node = match[id]
    if type(node) == "table" then
      node = node[#node]
    end
    if not node or node:range() ~= 0 then
      return
    end
    local lines = type(source) == "number" and vim.api.nvim_buf_get_lines(source, 0, -1, false)
      or vim.split(source, "\n")
    for i = 2, #lines do
      if lines[i] == "---" then
        metadata[id] = metadata[id] or {}
        metadata[id].range = { 1, 0, i - 1, 0 }
        return
      end
    end
  end, { force = true })
end

return M
