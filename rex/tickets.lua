-- rex-linear: begin
-- Press cmd+i to open your Linear tickets in a floating pane, and press it again
-- (or q) to close them. If macOS lets the script read the keyboard, holding
-- cmd+i and letting go also closes them. The key is also set in the tickets
-- script (PEEK_KEY_CODE), which watches for the release.
local tickets_peek
rex.action{
  name  = "tickets_peek",
  title = "Peek at Linear Tickets",
  run   = function(ctx, args)
    if tickets_peek then
      local open = tickets_peek
      tickets_peek = nil
      local _, err = rex.session.close_layer(open)
      if err == nil then return end
      -- Already closed by letting go of the key, so open a new one.
    end
    local layer, err = rex.session.new_layer{
      session_id = ctx.session_id,
      bounds = { 0.15, 0.15, 0.7, 0.7 },
      focus = false,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "Tickets",
        options = {
          shell = "none",
          command = { os.getenv("HOME") .. "/.local/bin/tickets", "peek" },
        },
      },
    }
    if err ~= nil then error(err, 0) end
    tickets_peek = { session_id = ctx.session_id, layer_id = layer.layer_id }
  end,
}
rex.bind("cmd+[KeyI]", "tickets_peek")
-- rex-linear: end
