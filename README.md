# Houdini APEX Script

插件版本：2026.12.17

**代码来源：本项目的全部原创代码均由 AI GPT-6.3 生成。**

## 开源许可

本项目原创代码采用 [The Unlicense](LICENSE)，可自由使用、修改、商用、闭源及再分发，无需署名。上述 AI 来源说明仅作记录，不是使用条件。

第三方依赖及来自 SideFX 的文档、节点说明等内容不在此授权范围内，仍适用各自的许可和使用条款。

## 简介

为 VS Code 提供离线 APEX Script 语言支持，无需启动 Houdini。打开 [示例脚本](examples/demo.apex) 即可试用。

从 [GitHub Releases](https://github.com/bo0inm/houdini-apex-support/releases/latest) 下载 VSIX，在 VS Code 命令面板中运行 **Extensions: Install from VSIX...**，选择下载的文件即可安装。

## 使用

支持 `.apex`、`.apexscript` 和 `.py` 文本文件。如果 `.py` 文件被识别为 Python，可点击右下角语言模式选择 **Houdini APEX Script**。混合项目可在工作区设置中区分两种脚本：

```json
{
  "files.associations": {
    "*.py": "python",
    "*.apex.py": "houdini-apex"
  }
}
```

| 功能 | Windows 快捷键 |
| --- | --- |
| 代码补全 / 参数提示 | Ctrl+Space / Ctrl+Shift+Space |
| 跳转定义 / 查找引用 | F12 / Shift+F12 |
| 重命名 / 格式化 | F2 / Shift+Alt+F |
| 快速修复缺失的 `apex.` 前缀 | Ctrl+. |

隐式变量 `graph`、`rigname`、`character` 无需声明。输入 `graph.` 查看图方法，悬停查看签名。方括号表示可选参数，省略号表示可变参数或未展开的端口。

```python
ctrl = graph.addNode('ctrl', 'TransformObject')
port = ctrl.port('xform')
```

上例中 `graph`、`ctrl`、`port` 分别按 `ApexGraphHandle`、`ApexNodeID`、`ApexPortID` 提示。插件根据对象类型查找 [SideFX 函数映射](https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptfunctionmappings.html)。类型未知时不提示映射方法。

例如，定义 `rig = ApexGraphHandle()` 后，`rig.addNode('ctrl', 'TransformObject')` 的首个参数为 `name`。使用命名空间调用 `apex.graph.addNode(rig, 'ctrl', 'TransformObject')` 时，首个参数为 `graph`，提示保留原始节点的完整输入列表。

按 `Shift+Alt+F` 格式化时，超过 `houdini-apex.formatting.maxLineLength` 的单行函数调用、参数声明、列表、字典和带括号的元组会展开为每行一项。默认行宽为 100，设为 0 可关闭自动换行。嵌套内容按展开后的行宽单独判断，字符串和注释保持完整。

静态诊断不执行脚本，不能替代 Houdini 编译器。Python 与 APEX 的语法差异、部分重载和模板可能导致误报或漏报。导航与重命名仅针对当前文档中的静态符号；没有源码声明的隐式变量不能重命名。存在解析错误时跳过格式化。

## 开发

开发环境：Node.js 26 / npm 12。运行 `npm ci` 安装依赖，`npm test` 执行测试。选择 **Debug APEX Script** 后按 F5，使用 VS Code 原生扩展开发宿主打开示例脚本。

[客户端](extension.js) 通过 IPC 启动 [语言服务器](server.js)。其他 LSP 客户端可运行 `node server.js --stdio`。[分析器](analysis.js) 使用 Lezer Python 语法树和 APEX 类型规则，每次收到增量修改后重新分析当前文档。[语言功能](features.js) 共用作用域和符号索引，TextMate 负责语法高亮。

## 函数定义与数据源

LSP 启动时直接读取 [nodesList.json](nodesList.json)。修改后重启语言服务器即可。子命名空间必须带 `apex.` 前缀：`apex.graph.findNode(graph, path)` 使用完整输入列表，而 `graph.findNode(path)` 中的 `graph` 是接收对象。

[方法索引](methods.json) 补充脚本别名、特殊函数及重载。对象方法同名时保留脚本映射的调用顺序，完整节点端口可在 `apex.命名空间.函数` 下查看。节点列表是文档元数据，按首个输入生成的候选不代表全部经过 Houdini 编译验证。

运行 `npm run generate` 从 SideFX 官网获取 [APEX Script 函数映射](https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptfunctionmappings.html)、[APEX 节点](https://www.sidefx.com/docs/houdini/nodes/apex/index.html)及相关语言和 SOP 页面，只更新 [方法索引](methods.json)，不会覆盖 [nodesList.json](nodesList.json)。

当前索引来源为 Houdini 22.0。长类型列表简写为 `T` 或 `TArray`，详细说明中列出完整类型和原地更新端口。`since` 表示底层节点首次支持的版本，不代表脚本别名的引入版本。

参考：[语言](https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptlanguage.html) · [内置函数](https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptfunctions.html)
