hl.monitor({
  output = "desc:AU Optronics 0xDE95",
  mode = "3840x2160@120",
  -- mode = "1920x1080@60",
  position = "0x0",
  scale = 1.875,
  -- scale = 1,
})

hl.monitor({
  output = "desc:XMD Mi TV 0x00000001",
  mode   = "1920x1080@60",
  mirror = "eDP-1"
})


hl.monitor({
  output = "desc: Sony SONY TV 0x01010101",
  mode   = "1920x1080@60",
  mirror = "eDP-1"
})

hl.monitor({
  output = "desc:Tianma Microelectronics Ltd. TL160MDMP01",
  mode = "3072x1920@165",
  -- cm = "hdr",
  -- sdrbrightness = 4,
  -- sdrsaturation = 0.98,
  bitdepth = 10,
  position = "0x0",
  scale = 1.5,
})

-- mirror eDP-1
hl.monitor({
  output = "desc:Hisense Electric Co. Ltd. HDMI 0x00000001",
  mode = "1920x1080@60",
  position = "auto",
  scale = 1,
  mirror = "eDP-1",
})

hl.monitor({
  output = "desc:ViewSonic Corporation VX2780-4K-hd VP9193140917",
  mode = "3840x2160@60",
  position = "auto",
  scale = 1.5,
})


hl.monitor({
  output = "desc:Stargate Technology HDMI demoset-1",
  mode = "3840x2160@60",
  position = "auto",
  scale = 1.5,
})
