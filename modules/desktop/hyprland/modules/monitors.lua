-- Monitor layout

hl.monitor({ output = "DP-1", mode = "preferred", position = "0x0", scale = "auto" })
hl.monitor({ output = "DP-2", mode = "preferred", position = "2560x-300", scale = "auto", transform = 1 })
hl.monitor({ output = "DP-3", mode = "preferred", position = "-1080x-300", scale = "auto", transform = 1 })

-- kvm mirror
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = "auto", mirror = "DP-1" })
