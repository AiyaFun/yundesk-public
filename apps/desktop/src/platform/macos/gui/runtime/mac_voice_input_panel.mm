#include "mac_voice_input_panel.h"

#import <Cocoa/Cocoa.h>

#include <cstdint>
#include <utility>

@interface YunDeskVoicePanel : NSPanel
@end

@implementation YunDeskVoicePanel
- (BOOL)canBecomeKeyWindow { return YES; }
- (BOOL)canBecomeMainWindow { return YES; }
@end

@interface YunDeskVoiceTextField : NSTextField
@property(nonatomic, copy) void (^onCmdEnter)(void);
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
      if ([event keyCode] == 36 || [event keyCode] == 76) {
        if (self.onCmdEnter) {
          self.onCmdEnter();
          return YES;
        }
      }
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
  YunDeskVoicePanel* panel_;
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
- (void)commitTextWithEnter:(BOOL)pressEnter closeAfter:(BOOL)closeAfter;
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

  const CGFloat width = 588.0;
  const CGFloat height = 52.0;
  NSRect frame = NSMakeRect(0, 0, width, height);
  panel_ = [[YunDeskVoicePanel alloc]
      initWithContentRect:frame
                styleMask:NSWindowStyleMaskBorderless
                  backing:NSBackingStoreBuffered
                    defer:NO];
  [panel_ setOpaque:NO];
  [panel_ setBackgroundColor:[NSColor clearColor]];
  [panel_ setHasShadow:YES];
  [panel_ setLevel:NSFloatingWindowLevel];
  [panel_ setHidesOnDeactivate:NO];
  [panel_ setReleasedWhenClosed:NO];
  [panel_ setMovableByWindowBackground:YES];
  [panel_ setCollectionBehavior:NSWindowCollectionBehaviorMoveToActiveSpace |
                                NSWindowCollectionBehaviorFullScreenAuxiliary];
  [panel_ setDelegate:self];

  NSVisualEffectView* glass = [[NSVisualEffectView alloc] initWithFrame:frame];
  [glass setMaterial:NSVisualEffectMaterialPopover];
  [glass setBlendingMode:NSVisualEffectBlendingModeBehindWindow];
  [glass setState:NSVisualEffectStateActive];
  [glass setWantsLayer:YES];
  glass.layer.cornerRadius = 14.0;
  glass.layer.masksToBounds = YES;
  glass.layer.borderWidth = 1.0;
  glass.layer.borderColor = [[NSColor colorWithWhite:0.5 alpha:0.25] CGColor];
  [panel_ setContentView:glass];

  input_field_ = [[YunDeskVoiceTextField alloc] initWithFrame:NSMakeRect(14, 11, 378, 30)];
  [input_field_ setPlaceholderString:@"语音 / 本地中文输入（Enter 发送并回车，⌘Enter 仅发送，Esc 关闭）"];
  [input_field_ setFont:[NSFont systemFontOfSize:14.0 weight:NSFontWeightRegular]];
  [input_field_ setBezeled:YES];
  [input_field_ setBezelStyle:NSTextFieldRoundedBezel];
  [input_field_ setFocusRingType:NSFocusRingTypeNone];
  [input_field_ setDelegate:self];
  __weak YunDeskVoicePanelController* weakSelf = self;
  input_field_.onCmdEnter = ^{
    YunDeskVoicePanelController* strongSelf = weakSelf;
    if (strongSelf) [strongSelf commitTextWithEnter:NO closeAfter:YES];
  };
  [glass addSubview:input_field_];

  NSButton* sendBtn = [NSButton buttonWithTitle:@"发送"
                                         target:self
                                         action:@selector(onSendClicked:)];
  [sendBtn setFrame:NSMakeRect(400, 10, 56, 32)];
  [sendBtn setBezelStyle:NSBezelStyleRounded];
  [sendBtn setFont:[NSFont systemFontOfSize:13.0 weight:NSFontWeightMedium]];
  [glass addSubview:sendBtn];

  NSButton* sendEnterBtn = [NSButton buttonWithTitle:@"发送 ↵"
                                              target:self
                                              action:@selector(onSendEnterClicked:)];
  [sendEnterBtn setFrame:NSMakeRect(460, 10, 76, 32)];
  [sendEnterBtn setBezelStyle:NSBezelStyleRounded];
  [sendEnterBtn setFont:[NSFont systemFontOfSize:13.0 weight:NSFontWeightSemibold]];
  if (@available(macOS 11.0, *)) {
    [sendEnterBtn setHasDestructiveAction:NO];
  }
  [sendEnterBtn setKeyEquivalent:@"\r"];
  [glass addSubview:sendEnterBtn];

  NSButton* closeBtn = [NSButton buttonWithTitle:@"✕"
                                          target:self
                                          action:@selector(onCloseClicked:)];
  [closeBtn setFrame:NSMakeRect(542, 10, 34, 32)];
  [closeBtn setBezelStyle:NSBezelStyleRounded];
  [closeBtn setBordered:NO];
  [closeBtn setFont:[NSFont systemFontOfSize:13.0 weight:NSFontWeightMedium]];
  [glass addSubview:closeBtn];
}

- (void)onSendClicked:(id)sender {
  (void)sender;
  debounce_gen_++;
  [self commitTextWithEnter:NO closeAfter:YES];
}

- (void)onSendEnterClicked:(id)sender {
  (void)sender;
  debounce_gen_++;
  [self commitTextWithEnter:YES closeAfter:YES];
}

- (void)onCloseClicked:(id)sender {
  (void)sender;
  [self closeAndNotify];
}

- (void)closeAndNotify {
  debounce_gen_++;
  auto close_cb = std::move(on_close_);
  [self hidePanel];
  if (close_cb) close_cb();
}

- (void)positionPanel {
  NSScreen* screen = [NSScreen mainScreen];
  if (!screen) return;
  NSRect visible = [screen visibleFrame];
  NSRect frame = [panel_ frame];
  CGFloat x = visible.origin.x + (visible.size.width - frame.size.width) * 0.5;
  CGFloat y = visible.origin.y + 64.0;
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

- (void)commitTextWithEnter:(BOOL)pressEnter closeAfter:(BOOL)closeAfter {
  if (!input_field_) return;
  NSTextView* editor = (NSTextView*)[input_field_ currentEditor];
  if (editor && [editor hasMarkedText]) return;

  NSString* text = [input_field_ stringValue];
  std::string payload;
  if (text && [text length] > 0) {
    const char* utf8 = [text UTF8String];
    if (utf8) payload = std::string(utf8);
  }
  [input_field_ setStringValue:@""];

  auto commit_cb = on_commit_;
  if (!payload.empty() && commit_cb) {
    commit_cb(payload);
    if (pressEnter) {
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(55 * NSEC_PER_MSEC)),
                     dispatch_get_main_queue(), ^{
                       commit_cb("\n");
                     });
    }
  } else if (pressEnter && commit_cb) {
    commit_cb("\n");
  }

  if (closeAfter) {
    [self closeAndNotify];
  }
}

- (void)controlTextDidChange:(NSNotification*)obj {
  (void)obj;
  if (!input_field_ || !auto_close_on_commit_) return;
  NSTextView* editor = (NSTextView*)[input_field_ currentEditor];
  if (editor && [editor hasMarkedText]) return;

  NSString* text = [input_field_ stringValue];
  if (!text || [text length] == 0) return;

  // Quick-voice mode (triggered by Option): commit cleanly 350ms after voice paste
  // finishes so full sentences land immediately without extra clicks.
  const uint64_t expected_gen = ++debounce_gen_;
  __weak YunDeskVoicePanelController* weakSelf = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(350 * NSEC_PER_MSEC)),
                 dispatch_get_main_queue(), ^{
                   YunDeskVoicePanelController* strongSelf = weakSelf;
                   if (!strongSelf || strongSelf->debounce_gen_ != expected_gen) return;
                   [strongSelf commitTextWithEnter:NO closeAfter:YES];
                 });
}

- (BOOL)control:(NSControl*)control
               textView:(NSTextView*)textView
    doCommandBySelector:(SEL)commandSelector {
  (void)control;
  if (commandSelector == @selector(insertNewline:)) {
    if ([textView hasMarkedText]) return NO;
    debounce_gen_++;
    [self commitTextWithEnter:YES closeAfter:YES];
    return YES;
  }
  if (commandSelector == @selector(cancelOperation:)) {
    [self closeAndNotify];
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
