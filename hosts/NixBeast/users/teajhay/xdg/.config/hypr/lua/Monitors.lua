hl.monitor({
  output = "DP-5",
  mode = "1920x1080@60.0",
  position = "0x0",
  scale = 1,
  --disabled = true
})

hl.monitor({
  output = "HDMI-A-1",
  mode = "3840x2160@120.0",
  position = "1920x0",
  scale = 2,
  cm = "hdredid",
  bitdepth = 10,
  vrr = 3,
  --disabled = true,
  min_luminance = 0,
  max_luminance = 800,
  max_avg_luminance = 150, -- 55"+; try about 150 on 42"/48" (my estimate)
  sdr_min_luminance = 0,
  sdr_max_luminance = 150,
  sdrbrightness = 0.6,
  sdrsaturation = 1,
})

--monitorv2 {

--    output   = HDMI-A-1

--    disabled = true

--}

--hl.config({
--    debug = {
--        overlay = true,
--        vfr = false,  -- disable VFR so the fps counter shows accurate numbers
--    }
--})

hl.config({
  render = {
    cm_auto_hdr = 0,
    direct_scanout = 1,
  },
})
