/*
 * @Author: DI JUNKUN
 * @Date: 2025-12-18
 * Copyright (c) 2025 by DI JUNKUN, All Rights Reserved.
 */

#include "clipboard.h"

#include <AppKit/AppKit.h>
#include <CoreFoundation/CoreFoundation.h>
#include <string>

#include "platform/clipboard_backend.h"
#include "rd_log.h"

namespace crossdesk {

static CFRunLoopRef g_monitor_runloop = nullptr;

std::string Clipboard::GetText() {
  @autoreleasepool {
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    NSString* string = [pasteboard stringForType:NSPasteboardTypeString];
    if (string == nil) {
      return "";
    }
    return std::string([string UTF8String]);
  }
}

bool Clipboard::SetText(const std::string& text) {
  @autoreleasepool {
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    [pasteboard clearContents];
    NSString* string = [NSString stringWithUTF8String:text.c_str()];
    if (string == nil) {
      LOG_ERROR("Clipboard::SetText: failed to create NSString");
      return false;
    }
    BOOL success = [pasteboard setString:string forType:NSPasteboardTypeString];
    return success == YES;
  }
}

bool Clipboard::HasText() {
  @autoreleasepool {
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    NSArray* types = [pasteboard types];
    return [types containsObject:NSPasteboardTypeString];
  }
}

std::string Clipboard::GetImagePngBase64(size_t max_raw_bytes) {
  @autoreleasepool {
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    NSData* data = [pasteboard dataForType:NSPasteboardTypePNG];
    if (!data) {
      NSData* tiff = [pasteboard dataForType:NSPasteboardTypeTIFF];
      if (tiff) {
        NSBitmapImageRep* rep = [NSBitmapImageRep imageRepWithData:tiff];
        if (rep) {
          data = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        }
      }
    }
    if (!data || data.length == 0) return "";
    if (data.length > max_raw_bytes) {
      NSBitmapImageRep* rep = [NSBitmapImageRep imageRepWithData:data];
      if (rep) {
        data = [rep representationUsingType:NSBitmapImageFileTypeJPEG
                                 properties:@{NSImageCompressionFactor: @0.82}];
      }
    }
    if (!data || data.length == 0 || data.length > max_raw_bytes) return "";
    NSString* b64 = [data base64EncodedStringWithOptions:0];
    return b64 && b64.UTF8String ? std::string(b64.UTF8String) : "";
  }
}

bool Clipboard::SetImagePngBase64(const std::string& base64) {
  @autoreleasepool {
    if (base64.empty()) return false;
    NSString* b64 = [NSString stringWithUTF8String:base64.c_str()];
    if (!b64) return false;
    NSData* data = [[NSData alloc] initWithBase64EncodedString:b64 options:0];
    if (!data || data.length < 4) return false;
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    [pasteboard clearContents];
    const uint8_t* bytes = static_cast<const uint8_t*>(data.bytes);
    const bool is_png = (bytes[0] == 0x89 && bytes[1] == 0x50 &&
                         bytes[2] == 0x4E && bytes[3] == 0x47);
    if (is_png) {
      return [pasteboard setData:data forType:NSPasteboardTypePNG] == YES;
    }
    NSImage* img = [[NSImage alloc] initWithData:data];
    if (!img) return false;
    return [pasteboard writeObjects:@[img]] == YES;
  }
}

std::optional<std::vector<std::string>> Clipboard::GetFiles() {
  @autoreleasepool {
    NSArray* urls = [[NSPasteboard generalPasteboard]
        readObjectsForClasses:@[[NSURL class]]
        options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    std::vector<std::string> paths;
    if (urls.count > 128) return std::nullopt;
    for (NSURL* url in urls) {
      if (url.fileURL && url.path.UTF8String) paths.emplace_back(url.path.UTF8String);
    }
    return paths;
  }
}

uint64_t Clipboard::ChangeCount() {
  @autoreleasepool { return [[NSPasteboard generalPasteboard] changeCount]; }
}

bool Clipboard::SetFiles(const std::vector<std::string>& paths) {
  @autoreleasepool {
    if (paths.empty()) return false;
    NSMutableArray* urls = [NSMutableArray arrayWithCapacity:paths.size()];
    for (const auto& path : paths) {
      NSString* value = [NSString stringWithUTF8String:path.c_str()];
      if (!value || !value.isAbsolutePath) return false;
      [urls addObject:[NSURL fileURLWithPath:value]];
    }
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];
    [pasteboard clearContents];
    return [pasteboard writeObjects:urls] == YES;
  }
}

namespace platform {

void RunClipboardMonitor(int) {
  @autoreleasepool {
    NSPasteboard* pasteboard = [NSPasteboard generalPasteboard];

    // Store RunLoop reference for waking up
    NSRunLoop* runLoop = [NSRunLoop currentRunLoop];
    g_monitor_runloop = [runLoop getCFRunLoop];
    if (g_monitor_runloop) {
      CFRetain(g_monitor_runloop);
    }

    // Track changeCount to detect clipboard changes
    // Use __block to allow modification inside the block
    __block NSInteger lastChangeCount = [pasteboard changeCount];

    LOG_INFO("Clipboard event monitoring started (macOS)");

    // Use a timer to periodically check changeCount
    // This is more reliable than NSPasteboardDidChangeNotification which may not be available
    NSTimer* timer =
        [NSTimer scheduledTimerWithTimeInterval:0.1
                                        repeats:YES
                                          block:^(NSTimer* timer) {
                                            if (!ClipboardMonitoring()) {
                                              [timer invalidate];
                                              return;
                                            }
                                            NSInteger currentChangeCount = [pasteboard changeCount];
                                            if (currentChangeCount != lastChangeCount) {
                                              lastChangeCount = currentChangeCount;
                                              HandleClipboardChange();
                                            }
                                          }];

    while (ClipboardMonitoring()) {
      @autoreleasepool {
        NSDate* date = [NSDate dateWithTimeIntervalSinceNow:0.1];
        [runLoop runMode:NSDefaultRunLoopMode beforeDate:date];
      }
    }

    // Cleanup
    [timer invalidate];
    if (g_monitor_runloop) {
      CFRelease(g_monitor_runloop);
      g_monitor_runloop = nullptr;
    }
  }
}

void WakeClipboardMonitor() {
  // Wake up the RunLoop immediately so it can observe monitoring shutdown.
  // This ensures the RunLoop exits promptly instead of waiting up to 0.1 seconds
  if (g_monitor_runloop) {
    CFRunLoopWakeUp(g_monitor_runloop);
  }
}

}  // namespace platform
}  // namespace crossdesk
