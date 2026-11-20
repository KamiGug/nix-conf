if AUDIO_MUTE.enabled then
  local state = {
    savedVolume = nil,
    volumeMuted = false,
  }

  local function notify(title, subtitle)
    hs.notify.new({ title = title, informativeText = subtitle }):deliver()
  end

  local function resolveDevice()
    if AUDIO_MUTE.device then
      return hs.audiodevice.findInputByName(AUDIO_MUTE.device)
    end
    return hs.audiodevice.defaultInputDevice()
  end

  local function toggle()
    local device = resolveDevice()
    if not device then
      notify("Microphone", "No input device found")
      return
    end

    local name = device:name()
    local muted = device:inputMuted()
    local nowMuted

    if muted == nil then
      if not state.volumeMuted then
        local volume = device:inputVolume()
        state.savedVolume = volume or 1
        device:setInputVolume(0)
      else
        device:setInputVolume(state.savedVolume or 1)
      end
      state.volumeMuted = not state.volumeMuted
      nowMuted = state.volumeMuted
    else
      if not device:setInputMuted(not muted) then
        notify("Microphone", name .. ": failed to set mute")
        return
      end
      nowMuted = not muted
    end

    notify("Microphone " .. (nowMuted and "muted" or "unmuted"), name)
  end

  hs.hotkey.new({ "alt", "cmd" }, "m", toggle):enable()
end
