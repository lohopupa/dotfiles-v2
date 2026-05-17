-- Workspace rules

for i = 1, 9 do
    hl.workspace_rule({ workspace = tostring(i), monitor = primary })
end
hl.workspace_rule({ workspace = "11", monitor = vertical })
hl.workspace_rule({ workspace = "12", monitor = secondary })
