var exec = require('cordova/exec');

exports.copyToTemp = function (url, success, error) {
    exec(success, error, 'IOSFileOpener', 'copyToTemp', [url]);
};