local lovepanels = {}

lovepanels.process = function(panels)
    local flat_panels = {}
    local root = panels

    root.id = "root"
    if not root.direction then
        root.direction = "horizontal"
    end

    local dup_count = {}

    -- Breadth-first search
    local q = {}

    table.insert(q, root)

    while q[1] do
        local node = table.remove(q)

        if not node.parent then
            node.x = 0
            node.y = 0
            node.w = love.graphics.getWidth()
            node.h = love.graphics.getHeight()
        else
            local direction = node.parent.direction

            if (love.graphics.getWidth() / love.graphics.getHeight()) < 1 then
                if direction == "horizontal" then
                    direction = "vertical"
                else
                    direction = "horizontal"
                end
            end
            if direction == "horizontal" then
                if not node.prev_sibling then
                    node.x = node.parent.x + (math.min(root.w, root.h) * node.parent.padding * 0.01)
                else
                    node.x = node.prev_sibling.x + node.prev_sibling.w
                end
                node.w = (
                    (node.parent.w - (math.min(root.w, root.h) * node.parent.padding * 0.01) * 2)
                    * (node.ratio / node.parent.total_children_ratio)
                )
                node.y = node.parent.y + (math.min(root.w, root.h) * node.parent.padding * 0.01)
                node.h = node.parent.h - (math.min(root.w, root.h) * node.parent.padding * 0.01) * 2
            elseif direction == "vertical" then
                if not node.prev_sibling then
                    node.y = node.parent.y + (math.min(root.w, root.h) * node.parent.padding * 0.01)
                else
                    node.y = node.prev_sibling.y + node.prev_sibling.h
                end
                node.h = (
                    (node.parent.h - (math.min(root.w, root.h) * node.parent.padding * 0.01) * 2)
                    * (node.ratio / node.parent.total_children_ratio)
                )
                node.x = node.parent.x + (math.min(root.w, root.h) * node.parent.padding * 0.01)
                node.w = node.parent.w - (math.min(root.w, root.h) * node.parent.padding * 0.01) * 2
            end
        end

        if node[1] then
            node.total_children_ratio = 0
            for i, child in ipairs(node) do
                if not child.id then
                    child.id = "panel"
                end
                if dup_count[child.id] ~= nil then
                    dup_count[child.id] = dup_count[child.id] + 1
                    child.id = child.id .. "(" .. dup_count[child.id] .. ")"
                else
                    dup_count[child.id] = 0
                end
                -- Defaults
                if child.ratio == nil then
                    child.ratio = 1
                end
                if child.direction == nil then
                    child.direction = "horizontal"
                end
                if not node.padding then
                    node.padding = 0
                end
                ---
                node.total_children_ratio =
                    (
                        node.total_children_ratio +
                        child.ratio
                    )
                child.parent = node
                if node[i - 1] then
                    child.prev_sibling = node[i - 1]
                end
                if node[i + 1] then
                    child.next_sibling = node[i + 1]
                end
                table.insert(q, 1, child)
            end
        end
        flat_panels[node.id] = node
    end

    return flat_panels
end

lovepanels.draw_debug = function(panels)
    love.graphics.push("all")
    for _, p in pairs(panels) do
        love.graphics.setColor(1, 0.5, 0.8)
        love.graphics.rectangle(
            "line",
            p.x,
            p.y,
            p.w,
            p.h
        )
    end
    love.graphics.pop()
end

return lovepanels
