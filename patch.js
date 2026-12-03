/* DFNF PATCH START */
(() => {
    const original = nativeUtils.shouldDisplayNotifications;
    if (typeof original !== 'function') {
        console.warn('[DFNF] Notification function not available');
        return;
    }
    const allow = value => value === false ? true : value;
    nativeUtils.shouldDisplayNotifications = function (...args) {
        const result = Reflect.apply(original, this, args);
        return result && typeof result.then === 'function'
            ? result.then(allow)
            : allow(result);
    };
})();
/* DFNF PATCH END */
