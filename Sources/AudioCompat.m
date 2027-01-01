#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

static NSString * const Playback=@"AVAudioSessionCategoryPlayback";
static NSString * const DefaultMode=@"AVAudioSessionModeDefault";

static BOOL isInputCategory(NSString *category) {
    return [category isEqualToString:@"AVAudioSessionCategoryPlayAndRecord"] ||
           [category isEqualToString:@"AVAudioSessionCategoryRecord"];
}

static void record(NSString *message) {
    NSLog(@"FNAUDIO %@",message);
    NSString *path=[NSHomeDirectory() stringByAppendingPathComponent:@"Documents/FnMacAudio.log"];
    NSData *data=[[message stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding];
    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) [data writeToFile:path atomically:YES];
    else {
        NSFileHandle *file=[NSFileHandle fileHandleForWritingAtPath:path];
        @try { [file seekToEndOfFile]; [file writeData:data]; [file closeFile]; }
        @catch (NSException *exception) {}
    }
}

static BOOL (*oldSimple)(id,SEL,NSString *,NSError **);
static BOOL (*oldOptions)(id,SEL,NSString *,NSUInteger,NSError **);
static BOOL (*oldModeOptions)(id,SEL,NSString *,NSString *,NSUInteger,NSError **);
static BOOL (*oldPolicy)(id,SEL,NSString *,NSString *,NSUInteger,NSUInteger,NSError **);
static BOOL (*oldMode)(id,SEL,NSString *,NSError **);

static BOOL simple(id self,SEL cmd,NSString *category,NSError **error) {
    return oldSimple(self,cmd,category,error);
}

static BOOL options(id self,SEL cmd,NSString *category,NSUInteger flags,NSError **error) {
    return oldOptions(self,cmd,category,flags,error);
}

static BOOL modeOptions(id self,SEL cmd,NSString *category,NSString *mode,NSUInteger flags,NSError **error) {
    return oldModeOptions(self,cmd,category,mode,flags,error);
}

static BOOL policy(id self,SEL cmd,NSString *category,NSString *mode,NSUInteger route,NSUInteger flags,NSError **error) {
    return oldPolicy(self,cmd,category,mode,route,flags,error);
}

static BOOL sessionMode(id self,SEL cmd,NSString *mode,NSError **error) {
    return oldMode(self,cmd,mode,error);
}

static BOOL installed=NO;

static void installAdapter(void) {
    if(installed)return;
    Class cls=NSClassFromString(@"AVAudioSession");
    if(!cls)return;

#define HOOK(selector,replacement,storage) do { \
    Method method=class_getInstanceMethod(cls,sel_registerName(selector)); \
    if(method)storage=(__typeof__(storage))method_setImplementation(method,(IMP)replacement); \
} while(0)

    HOOK("setCategory:error:",simple,oldSimple);
    HOOK("setCategory:withOptions:error:",options,oldOptions);
    HOOK("setCategory:mode:options:error:",modeOptions,oldModeOptions);
    HOOK("setCategory:mode:routeSharingPolicy:options:error:",policy,oldPolicy);
    HOOK("setMode:error:",sessionMode,oldMode);

    installed=YES;
    record(@"Microphone-safe adapter installed; AVAudioSession arguments pass through unchanged.");
}

static void activatePlayback(void) {
    installAdapter();
    record(@"Forced Playback activation disabled; Fortnite controls its own audio session.");
}

__attribute__((constructor)) static void loadAudioAdapter(void) {
    @autoreleasepool { installAdapter(); }
    dispatch_async(dispatch_get_main_queue(), ^{
        activatePlayback();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,3*NSEC_PER_SEC),dispatch_get_main_queue(),^{ activatePlayback(); });
    });
}
