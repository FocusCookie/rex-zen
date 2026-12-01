-- Zen mode: toggles empty spacer panes left/right of the current tab's whole
-- layout. State = presence of blocks labelled zen-spacer.
local SPACER = "zen-spacer"
local SIDE = 0.25 -- share of window width per side

local function spacer()
	return {
		block = {
			flavor = "com.superlogical.terminal.shell",
			label = SPACER,
			options = {
				shell = "none",
				command = { "sh", "-c", "stty -echo -icanon; printf '\\033[?25l\\033[2J'; exec sleep 2147483647" },
			},
		},
	}
end

local function find_window(view, block_id)
	for _, w in ipairs(view.windows or {}) do
		for _, layer in ipairs(w.layers or {}) do
			for _, b in ipairs(layer.blocks or {}) do
				if b.block_id == block_id then
					return w
				end
			end
		end
	end
end

rex.action({
	name = "zen_toggle",
	title = "Toggle Zen Margins",
	run = function(ctx, args)
		local side = args.side or SIDE
		local view, err = rex.session.view({})
		if not view then
			error(err, 0)
		end
		local w = find_window(view, ctx.block_id)
		if not w then
			error("block not in a window", 0)
		end
		local tiled = w.layers[1]
		local spacers = {}
		for _, b in ipairs(tiled.blocks or {}) do
			if b.label == SPACER then
				table.insert(spacers, b.block_id)
			end
		end
		if #spacers > 0 then
			for _, id in ipairs(spacers) do
				local _, e = rex.call("block.close", { session_id = ctx.session_id, block_id = id })
				if e then
					error(e, 0)
				end
			end
			return { zen = false, window_id = w.window_id }
		end
		local root = tiled.layout
		local anchor = root.split and root.split.split_id or root.block_id
		-- left spacer: gets `side` of the whole width
		local l, e1 = rex.session.new_split({
			anchor_id = anchor,
			direction = "horizontal",
			side = "before",
			ratio = side,
			focus = false,
			layout = spacer(),
		})
		if not l then
			error(e1, 0)
		end
		-- right spacer beside the new root split (left spacer + old content)
		local r, e2 = rex.session.new_split({
			anchor_id = l.split_ids[1],
			direction = "horizontal",
			side = "after",
			ratio = 1 - side,
			focus = false,
			layout = spacer(),
		})
		if not r then
			error(e2, 0)
		end
		-- The app's "Autobalance Splits" setting evens out the panes shortly after
		-- a split is added. Set both borders a few times so ours is the last word.
		for _ = 1, 3 do
			rex.exec({ "sleep", "0.2" })
			local _, e3 = rex.session.resize_pane({
				direction = "horizontal",
				before_block_id = ctx.block_id,
				after_block_id = r.block_ids[1],
				ratio = 1 - side,
			})
			if e3 then
				error(e3, 0)
			end
			-- the left share is relative to (1 - side)
			local _, e4 = rex.session.resize_pane({
				direction = "horizontal",
				before_block_id = l.block_ids[1],
				after_block_id = ctx.block_id,
				ratio = side / (1 - side),
			})
			if e4 then
				error(e4, 0)
			end
		end
		return { zen = true, window_id = w.window_id, spacers = { l.block_ids[1], r.block_ids[1] } }
	end,
})
