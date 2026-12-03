const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const code = fs.readFileSync(path.join(__dirname, '../patch.js'), 'utf8');
function patched(original) {
    const nativeUtils = { shouldDisplayNotifications: original, untouched: 123 };
    vm.runInNewContext(code, { nativeUtils, console });
    return nativeUtils;
}
test('false becomes true, true stays true, other values preserved', () => {
    for (const value of [false, true, null, undefined, 0, 'x']) {
        const mod = patched(() => value);
        assert.equal(mod.shouldDisplayNotifications(), value === false ? true : value);
        assert.equal(mod.untouched, 123);
    }
});
test('keeps receiver and arguments', () => {
    const mod = patched(function (a, b) { assert.equal(this.untouched, 123); assert.deepEqual([a, b], [1, 2]); return false; });
    assert.equal(mod.shouldDisplayNotifications(1, 2), true);
});
test('preserves asynchronous behavior and rejection', async () => {
    assert.equal(await patched(async () => false).shouldDisplayNotifications(), true);
    await assert.rejects(patched(async () => { throw Error('example'); }).shouldDisplayNotifications(), /example/);
});
