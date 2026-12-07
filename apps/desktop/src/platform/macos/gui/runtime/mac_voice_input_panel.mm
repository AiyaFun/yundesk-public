#include "mac_voice_input_panel.h"

#import <Cocoa/Cocoa.h>

#include <cstdint>
#include <utility>

@interface YunDeskVoiceTextField : NSTextField
@end

@implementation YunDeskVoiceTextField

// Slint/winit does not install a standard macOS Edit menu, so Cmd+V/C/X/A/Z
// are ignored by NSTextField unless handled explicitly in performKeyEquivalent.
// Voice tools like Doubao commit recognized text by posting Cmd+V.
- (BOOL)performKeyEquivalent:(NSEvent*)event {
  if ([event type] == NSEventTypeKeyDown) {
    NSEventModifierFlags flags =
        [event modifierFlags] & NSEventModifierFlagDeviceIndependentFlagsMask;
    if (flags == NSEventModifierFlagCommand) {
      NSString* chars = [[event charactersIgnoringModifiers] lowercaseString];
      if ([chars isEqualToString:@"v"]) {
        if ([NSApp sendAction:@selector(paste:) to:nil from:self]) return YES;
        NSString* clip = [[NSPasteboard generalPasteboard] stringForType:NSPasteboardTypeString];
        if (clip && [clip length] > 0) {
          NSText* editor = [self currentEditor];
          if (editor) {
            [editor replaceCharactersInRange:[editor selectedRange] withString:clip];
          } else {
            [self setStringValue:[[self stringValue] stringByAppendingString:clip]];
          }
          [[NSNotificationCenter defaultCenter]
              postNotificationName:NSControlTextDidChangeNotification
                            object:self];
          return YES;
        }
      } else if ([chars isEqualToString:@"c"]) {
        return [NSApp sendAction:@selector(copy:) to:nil from:self];
      } else if ([chars isEqualToString:@"x"]) {
        return [NSApp sendAction:@selector(cut:) to:nil from:self];
      } else if ([chars isEqualToString:@"a"]) {
        return [NSApp sendAction:@selector(selectAll:) to:nil from:self];
      } else if ([chars isEqualToString:@"z"]) {
        return [NSApp sendAction:NSSelectorFromString(@"undo:") to:nil from:self];
      }
    }
  }
  return [super performKeyEquivalent:event];
}

@end

@interface YunDeskVoicePanelController : NSObject <NSTextFieldDelegate, NSWindowDelegate> {
 @public
  NSWindow* panel_;
  YunDeskVoiceTextField* input_field_;
  std::function<void(const std::string&)> on_commit_;
  std::function<void()> on_close_;
  uint64_t debounce_gen_;
  BOOL closing_programmatically_;
  BOOL auto_close_on_commit_;
}
- (void)showWithCommit:(std::function<void(const std::string&)>)onCommit
                 close:(std::function<void()>)onClose
     autoCloseOnCommit:(BOOL)autoClose
        startDictation:(BOOL)startDictation;
- (void)hidePanel;
- (void)flushCurrentText:(BOOL)sendNewlineIfEmpty;
@end

@implementation YunDeskVoicePanelController

- (instancetype)init {
  self = [super init];
  if (self) {
    debounce_gen_ = 0;
    closing_programmatically_ = NO;
  }
  return self;
}

- (void)ensurePanel {
  if (panel_) return;

  NSRect frame = NSMakeRect(0, 0, 480, 68);
  panel_ = [[NSWindow alloc]
      initWithContentRect:frame
                styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable)
                  backing:NSBackingStoreBuffered
                    defer:NO];
  [panel_ setTitle:@"YunDesk 语音输入（按 Option 说话，自动实时发送到远程）"];
  [panel_ setLevel:NSFloatingWindowLevel];
  [panel_ setHidesOnDeactivate:NO];
  [panel_ setReleasedWhenClosed:NO];
  [panel_ setCollectionBehavior:NSWindowCollectionBehaviorMoveToActiveSpace |
                                NSWindowCollectionBehaviorFullScreenAuxiliary];
  [panel_ setDelegate:self];

  NSView* content = [panel_ contentView];
  input_field_ = [[YunDeskVoiceTextField alloc] initWithFrame:NSMakeRect(14, 16, 452, 34)];
  [input_field_ setPlaceholderString:@"按 Option 唤醒豆包语音说话，识别完成自动上屏到远程..."];
  [input_field_ setFont:[NSFont systemFontOfSize:15.0 weight:NSFontWeightRegular]];
  [input_field_ setBezeled:YES];
  [input_field_ setBezelStyle:NSTextFieldRoundedBezel];
  [input_field_ setFocusRingType:NSFocusRingTypeDefault];
  [input_field_ setDelegate:self];
  [input_field_ setAutoresizingMask:NSViewWidthSizable | NSViewMinYMargin];
  [content addSubview:input_field_];
}

- (void)positionPanel {
  NSScreen* screen = [NSScreen mainScreen];
  if (!screen) return;
  NSRect visible = [screen visibleFrame];
  NSRect frame = [panel_ frame];
  CGFloat x = visible.origin.x + (visible.size.width - frame.size.width) * 0.5;
  CGFloat y = visible.origin.y + 72.0;
  [panel_ setFrameOrigin:NSMakePoint(x, y)];
}

- (void)showWithCommit:(std::function<void(const std::string&)>)onCommit
                 close:(std::function<void()>)onClose
     autoCloseOnCommit:(BOOL)autoClose
        startDictation:(BOOL)startDictation {
  [self ensurePanel];
  on_commit_ = std::move(onCommit);
  on_close_ = std::move(onClose);
  auto_close_on_commit_ = autoClose;
  debounce_gen_++;
  [input_field_ setStringValue:@""];
  [self positionPanel];
  [NSApp activateIgnoringOtherApps:YES];
  [panel_ makeKeyAndOrderFront:nil];
  [panel_ makeFirstResponder:input_field_];
  if (startDictation) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(80 * NSEC_PER_MSEC)),
                   dispatch_get_main_queue(), ^{
                     [NSApp sendAction:NSSelectorFromString(@"startDictation:")
                                    to:nil
                                  from:nil];
                   });
  }
}

- (void)hidePanel {
  if (!panel_) return;
  debounce_gen_++;
  closing_programmatically_ = YES;
  [input_field_ setStringValue:@""];
  [panel_ orderOut:nil];
  closing_programmatically_ = NO;
  on_commit_ = nullptr;
  on_close_ = nullptr;
}

- (void)flushCurrentText:(BOOL)sendNewlineIfEmpty {
  if (!input_field_) return;
  NSTextView* editor = (NSTextView*)[input_field_ currentEditor];
  if (editor && [editor hasMarkedText]) return;

  NSString* text = [input_field_ stringValue];
  if (text && [text length] > 0) {
    const char* utf8 = [text UTF8String];
    std::string payload = utf8 ? std::string(utf8) : std::string();
    [input_field_ setStringValue:@""];
    if (!payload.empty() && on_commit_) {
      on_commit_(payload);
      if (auto_close_on_commit_) {
        auto close_cb = std::move(on_close_);
        [self hidePanel];
        if (close_cb) close_cb();
      }
    }
  } else if (sendNewlineIfEmpty && on_commit_) {
    on_commit_("\n");
  }
}

- (void)controlTextDidChange:(NSNotification*)obj {
  (void)obj;
  if (!input_field_) return;
  NSTextView* editor = (NSTextView*)[input_field_ currentEditor];
  if (editor && [editor hasMarkedText]) return;

  NSString* text = [input_field_ stringValue];
  if (!text || [text length] == 0) return;

  const uint64_t expected_gen = ++debounce_gen_;
  __weak YunDeskVoicePanelController* weakSelf = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(180 * NSEC_PER_MSEC)),
                 dispatch_get_main_queue(), ^{
                   YunDeskVoicePanelController* strongSelf = weakSelf;
                   if (!strongSelf || strongSelf->debounce_gen_ != expected_gen) return;
                   [strongSelf flushCurrentText:NO];
                 });
}

- (BOOL)control:(NSControl*)control
               textView:(NSTextView*)textView
    doCommandBySelector:(SEL)commandSelector {
  (void)control;
  if (commandSelector == @selector(insertNewline:)) {
    if ([textView hasMarkedText]) return NO;
    debounce_gen_++;
    [self flushCurrentText:YES];
    return YES;
  }
  if (commandSelector == @selector(cancelOperation:)) {
    [panel_ performClose:nil];
    return YES;
  }
  return NO;
}

- (void)windowWillClose:(NSNotification*)notification {
  (void)notification;
  debounce_gen_++;
  if (closing_programmatically_) return;
  auto close_cb = std::move(on_close_);
  on_commit_ = nullptr;
  on_close_ = nullptr;
  if (close_cb) close_cb();
}

@end

namespace crossdesk {

namespace {
YunDeskVoicePanelController* SharedVoicePanelController() {
  static YunDeskVoicePanelController* controller = [[YunDeskVoicePanelController alloc] init];
  return controller;
}
}  // namespace

void ShowMacVoiceInputPanel(std::function<void(const std::string&)> on_commit,
                            std::function<void()> on_close,
                            bool auto_close_on_commit,
                            bool start_dictation) {
  auto commit_copy = std::move(on_commit);
  auto close_copy = std::move(on_close);
  BOOL auto_close = auto_close_on_commit ? YES : NO;
  BOOL dictation = start_dictation ? YES : NO;
  if ([NSThread isMainThread]) {
    [SharedVoicePanelController() showWithCommit:std::move(commit_copy)
                                           close:std::move(close_copy)
                               autoCloseOnCommit:auto_close
                                  startDictation:dictation];
  } else {
    dispatch_async(dispatch_get_main_queue(), ^{
      [SharedVoicePanelController() showWithCommit:commit_copy
                                             close:close_copy
                                 autoCloseOnCommit:auto_close
                                    startDictation:dictation];
    });
  }
}

void TileMacDualWindows(void* left_nsview, void* right_nsview) {
  auto apply = ^{
    NSView* leftView = (__bridge NSView*)left_nsview;
    NSView* rightView = (__bridge NSView*)right_nsview;
    NSWindow* leftWin = leftView ? [leftView window] : nil;
    NSWindow* rightWin = rightView ? [rightView window] : nil;
    if (!leftWin || !rightWin || leftWin == rightWin) return;

    auto doTile = ^(BOOL animate) {
      if (!leftWin.isVisible || !rightWin.isVisible) return;
      NSScreen* screen = [leftWin screen] ?: [NSScreen mainScreen];
      if (!screen) return;
      NSRect visible = [screen visibleFrame];
      CGFloat halfW = floor(visible.size.width * 0.5);
      NSRect leftRect = NSMakeRect(visible.origin.x, visible.origin.y, halfW, visible.size.height);
      NSRect rightRect = NSMakeRect(visible.origin.x + halfW, visible.origin.y,
                                    visible.size.width - halfW, visible.size.height);
      [leftWin setFrame:leftRect display:YES animate:animate];
      [rightWin setFrame:rightRect display:YES animate:animate];
      [leftWin orderFront:nil];
      [rightWin makeKeyAndOrderFront:nil];
    };

    if (([leftWin styleMask] & NSWindowStyleMaskFullScreen) != 0) {
      [leftWin toggleFullScreen:nil];
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(750 * NSEC_PER_MSEC)),
                     dispatch_get_main_queue(), ^{ doTile(NO); });
      return;
    }

    doTile(NO);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(80 * NSEC_PER_MSEC)),
                   dispatch_get_main_queue(), ^{ doTile(NO); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(240 * NSEC_PER_MSEC)),
                   dispatch_get_main_queue(), ^{ doTile(NO); });
  };
  if ([NSThread isMainThread]) {
    apply();
  } else {
    dispatch_async(dispatch_get_main_queue(), apply);
  }
}

void HideMacVoiceInputPanel() {
  if ([NSThread isMainThread]) {
    [SharedVoicePanelController() hidePanel];
  } else {
    dispatch_async(dispatch_get_main_queue(), ^{
      [SharedVoicePanelController() hidePanel];
    });
  }
}

}  // namespace crossdesk
