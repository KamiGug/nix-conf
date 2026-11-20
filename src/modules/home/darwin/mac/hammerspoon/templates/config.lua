PREFIX = "{{ prefixMods }}"
TERMINAL = "{{ terminal }}"
AUDIO_MUTE = {
    enabled = {% if audioMute.enabled %}true{% else %}false{% endif %},
    device = {% if audioMute.device %}"{{ audioMute.device }}"{% else %}nil{% endif %},
}
