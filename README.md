# cordova-plugin-ios-file-opener

A Cordova plugin to solve the **Security Scope** issue when accessing shared files on iOS (Inbox, Mail, Files App, or Third-party apps).

## The Problem
In modern iOS versions, when a file is shared with your app (e.g., using "Open With"), it is placed in a secure container. Even if you have the file URL (starting with file:///private/var/mobile/...), standard Cordova File plugins will fail to read it with a Security Error (Code 5) or Not Found (Code 1).

This happens because the file requires a "Security Scope" to be activated at the native level before the app's WebView can access the binary data.

## The Solution
This plugin provides a native bridge to invoke startAccessingSecurityScopedResource(). It:
1. Unlocks the shared resource.
2. Copies the file to your app's safe /tmp/ directory.
3. Returns a new, accessible URL that can be read by any standard method (FileReader, XHR, or HttpClient).

## Installation
```bash
cordova plugin add cordova-plugin-ios-file-opener
```
*Note: This plugin automatically adds cordova-plugin-add-swift-support as a dependency.*

## Usage

The plugin exposes a global object IOSFileOpener.

### copyToTemp(url, success, error)

| Parameter | Type | Description |
| :--- | :--- | :--- |
| url | string | The original iOS file URL (usually starts with file:///private/...) |
| success | function | Callback returns the new temporary file URL. |
| error | function | Callback returns the native error message. |

#### Example (Angular/Ionic/TypeScript)
```
declare var IOSFileOpener: any;

public processExternalFile(originalUrl: string) {
IOSFileOpener.copyToTemp(originalUrl, (safeUrl: string) => {
    console.log('✅ File unlocked and copied to:', safeUrl);
    
        window.resolveLocalFileSystemURL(safeUrl, (fileEntry: any) => {
           // Proceed to read as ArrayBuffer, Blob, etc.
        });
    
    }, (err: any) => {
        console.error('❌ Failed to unlock file:', err);
    });
}
```

## Integration with "Open With" (Cold Start)
If your app is launched via a shared file while it was closed (Cold Start), use this plugin inside your global handleOpenURL function:

```
function handleOpenURL(url) {
    setTimeout(function() {
        if (window.IOSFileOpener) {
            window.IOSFileOpener.copyToTemp(url, (safeUrl) => {
                // Handle the new safe URL
            }, (err) => {
                console.error(err);
            });
        }
    }, 0);
}
```
## Requirements
* iOS: 11.0 or higher.
* Cordova: 9.0.0 or higher.
* Swift Support: Managed automatically by dependency.

## License
MIT