#ifndef CROSSDESK_MAC_VOICE_INPUT_PANEL_H_
#define CROSSDESK_MAC_VOICE_INPUT_PANEL_H_

#include <functional>
#include <string>

namespace crossdesk {

void ShowMacVoiceInputPanel(std::function<void(const std::string&)> on_commit,
                            std::function<void()> on_close,
                            bool auto_close_on_commit = false,
                            bool start_dictation = false);
void HideMacVoiceInputPanel();
void TileMacDualWindows(void* left_nsview, void* right_nsview);

}  // namespace crossdesk

#endif  // CROSSDESK_MAC_VOICE_INPUT_PANEL_H_
