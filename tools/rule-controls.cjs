'use strict';

// RA3E 隐藏日冕 PvE 和散矿，因为基础包不提供阵营、矿点和 AI 替换表。
// 这里只修改前端控件，不移动 EnhancerCorona 的规则槽，也不改变地图读取接口。
// 布局、配套模板、语言键和构建步骤见同目录 RULE-CONTROLS.md。
// 只处理 RA3E 的 CoronaUIMain 扩展规则面板。Node.js 18+，仅使用内置模块。
// 1. node rule-controls.cjs unpack Additional/Data/aptui .work/rules/base
// 2. ra3apt-cli.exe expand .work/rules/base/CoronaUIMain.apt -o .work/rules/base/edit.xml
// 3. node rule-controls.cjs both .work/rules/base/edit.xml .work/rules/next/edit.xml
// 4. ra3apt-cli.exe build .work/rules/next/edit.xml -o .work/rules/next/CoronaUIMain.apt
// none 为 RA3E 默认。pve、scatter、both 分别恢复阵营扩展、散矿、两者。
// 上述步骤只生成源和 APT。还需按说明保留原 DAT、编译资产流、补翻译并测试。
// 凡是手改过的同一段控件，先核对差异。脚本拒绝覆盖不同结构和已有输出。

const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');

// 此处只读取三项无外部引用的裸 APT 流。不要用于带贴图和几何的其他面板。
// 读取 manifest 中的资源名及实际大小，不能假设编译后 .bin 中偏移仍然相同。
function unpack(dir, dest) {
    const read = ext => fs.readFileSync(path.join(dir, 'coronauimain.' + ext));
    const m = read('manifest'), b = read('bin');
    const u32 = pos => m.readUInt32LE(pos);
    assert.equal(u32(12), 3, '需要包含 apt、const、dat 的原始三项流');
    assert.equal(u32(4), b.readUInt32LE(0), 'manifest 与 bin 不是同一组');
    assert.equal(u32(16) + 4, b.length);
    const names = 48 + 48 * 3 + u32(32) + u32(36);
    const files = new Map();
    let pos = 4;
    for (let i = 0; i < 3; ++i) {
        const entry = 48 + 48 * i, size = u32(entry + 32);
        const start = names + u32(entry + 24), end = m.indexOf(0, start);
        assert(end > start && pos + size <= b.length);
        const name = m.toString('ascii', start, end);
        const ext = name.split('_').at(-1);
        assert(['apt', 'const', 'dat'].includes(ext));
        assert.equal(name, 'Apt' + ext[0].toUpperCase() + ext.slice(1) + 'Data:CoronaUIMain_' + ext);
        const offset = b.readUInt32LE(pos + 4), length = b.readUInt32LE(pos + 8);
        assert(offset === 12 && length > 0 && offset + length <= size);
        files.set('CoronaUIMain.' + ext, b.subarray(pos + offset, pos + offset + length));
        pos += size;
    }
    assert.equal(pos, b.length);
    assert.equal(files.size, 3);
    fs.mkdirSync(dest, {recursive: true});
    for (const name of files.keys()) assert(!fs.existsSync(path.join(dest, name)), name + ' 已存在');
    for (const [name, data] of files) fs.writeFileSync(path.join(dest, name), data, {flag: 'wx'});
}

// 正式 APT 为 createTab 预留 9 个寄存器。参考 SWF 重新转换时可能省掉未使用的 r8。
// 复用禁超武的指令形状。createCheckBox 自行追加刷新、可用性和点击处理程序。
// 仅改读写临时对象的寄存器，pushbyte 4 是调用参数个数，不能改。
function edit(xml, mode) {
    const nl = xml.includes('\r\n') ? '\r\n' : '\n';
    const lines = xml.split(nl);
    const find = value => {
        const i = lines.findIndex(s => s.trim() === value);
        assert(i >= 0 && !lines.slice(i + 1).some(s => s.trim() === value), '需要唯一定位 ' + value);
        return i;
    };
    const tab = find('pushconst "createTab"');
    const header = lines[tab + 1];
    assert.match(header.trim(), /^function \(\)\(regs:[89], reg1:this, reg2:_global\)$/);
    // 恢复散矿时需要 r8。所有输出统一沿用 RA3E 原始布局。
    lines[tab + 1] = header.replace('regs:8,', 'regs:9,');
    const first = find('callnamedmethodpop "createLanWarning"') + 6;
    const sw = find('pushconst "DisableSuperWeaponCheckBox_VALUE"');
    const end = find('pushconst "$RULE:AICheatMultiplier"') - 4;
    assert(tab < first && first <= sw && sw < end);
    const source = lines.slice(sw, sw + 35).join(nl) + nl;
    assert.equal(lines[sw + 34].trim(), 'callnamedmethodpop "createTextField"');
    assert.equal((source.match(/getnamedmember "CONTENT_LINE_[23]_Y"/g) || []).length, 2);
    assert.equal((source.match(/(?:push|set)reg 4\b/g) || []).length, 3);
    for (const n of [2, 3, 4]) find('pushconst "CONTENT_LINE_' + n + '_Y"');

    // 区域以 LAN 提示层的隐藏操作结束为起点，在 AI 倍率标签之前结束。
    // 依次排放控件，复选框及标签必须同时引用相同行号。
    function layout(option) {
        let row = 2;
        function block(rule, instance, reg) {
            const y = 'CONTENT_LINE_' + row++ + '_Y';
            return source.replaceAll('DisableSuperWeapon', rule)
                .replaceAll('noSuperWeapons', instance)
                .replace(/((?:push|set)reg )4\b/g, (_, op) => op + reg)
                .replace(/CONTENT_LINE_[23]_Y/g, y);
        }
        let result = '';
        if (option === 'pve' || option === 'both') result += block('CoronaPVE', 'enhancedMode', 5);
        result += block('DisableSuperWeapon', 'noSuperWeapons', 4);
        if (option === 'scatter' || option === 'both') result += block('ScatterOreNode', 'scatterOreNode', 8);
        return result;
    }
    const current = lines.slice(first, end).join(nl) + nl;
    assert(modes.some(m => layout(m) === current), '控件区域含其他修改，请人工核对 createTab');
    return lines.slice(0, first).join(nl) + nl + layout(mode) + lines.slice(end).join(nl);
}

const modes = ['none', 'pve', 'scatter', 'both'];
const [mode, input, output] = process.argv.slice(2);
if (!input || !output || process.argv.length !== 5 || !['unpack', ...modes].includes(mode)) {
    console.error('node rule-controls.cjs unpack <aptui> <目录> 或 <none|pve|scatter|both> <原 XML> <新 XML>');
    process.exitCode = 2;
} else if (mode === 'unpack') {
    unpack(input, output);
} else {
    const result = edit(fs.readFileSync(input, 'utf8'), mode);
    fs.mkdirSync(path.dirname(output), {recursive: true});
    fs.writeFileSync(output, result, {flag: 'wx'});
}
