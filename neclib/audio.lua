local function new()
    local AudioPlayer = {
        music_voices = {},
    }

    function AudioPlayer.initialize(options)
        options = options or {}
        if not lstg.Audio.setDevice() then
            error("Failed to open the default audio output device")
        end
        lstg.Audio.setBusVolume("master", options.master or 1)
        lstg.Audio.setBusVolume("sound_effect", options.sound_effect or 1)
        lstg.Audio.setBusVolume("music", options.music or 1)
    end

    function AudioPlayer.playSound(name, volume, pan)
        return lstg.Audio.playSound(name, {
            volume = volume or 1,
            pan = pan or 0,
        })
    end

    function AudioPlayer.playMusic(name, options)
        AudioPlayer.stopMusic(name)
        local voice = lstg.Audio.playMusic(name, options or {})
        AudioPlayer.music_voices[name] = voice
        return voice
    end

    function AudioPlayer.stopMusic(name)
        local voice = AudioPlayer.music_voices[name]
        if not voice then
            return false
        end
        local stopped = lstg.Audio.stop(voice)
        AudioPlayer.music_voices[name] = nil
        return stopped
    end

    function AudioPlayer.pauseMusic(name)
        local voice = AudioPlayer.music_voices[name]
        return voice and lstg.Audio.pause(voice) or false
    end

    function AudioPlayer.resumeMusic(name)
        local voice = AudioPlayer.music_voices[name]
        return voice and lstg.Audio.resume(voice) or false
    end

    function AudioPlayer.getMusicState(name)
        local voice = AudioPlayer.music_voices[name]
        return voice and lstg.Audio.getState(voice) or "stopped"
    end

    return AudioPlayer

end

return { new = new }
