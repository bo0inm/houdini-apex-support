# Houdini APEX Script

## Overview · 简介

Offline APEX Script support for VS Code.

*AI generated all original code in this project.*

为 VS Code 提供离线 APEX Script 语言支持。

*本项目的全部原创代码均由 AI 生成。*

## Usage · 使用

VS Code recognizes `.apex` and `.apexscript` files automatically. For a single `.py` file, click the language mode in the lower right and select **Houdini APEX Script**.

To treat **all** `.py` files in this workspace as APEX Script, add this to `.vscode/settings.json`:

插件自动识别 `.apex` 和 `.apexscript` 文件。要为单个 `.py` 文件启用支持，点击右下角的语言模式，选择 **Houdini APEX Script**。

要将工作区内的**所有** `.py` 文件识别为 APEX Script，请在 `.vscode/settings.json` 中添加以下配置：

```json
{
  "files.associations": {
    "**/*.py": "houdini-apex"
  }
}
```

### Completion · 代码补全

Use `graph`, `rigname`, and `character` without declaring them. Type `graph.` to list methods. Hover over a method to see its signature.

The extension infers `ApexGraphHandle` for `graph`, `ApexNodeID` for `ctrl`, and `ApexPortID` for `port`. It suggests [mapped methods][mapping] only when it knows the object type.

In signatures, brackets mark optional arguments. An ellipsis indicates variable arguments or omitted ports.

`graph`、`rigname` 和 `character` 无需声明。输入 `graph.` 查看方法列表，悬停在方法名上查看签名。

插件将 `graph`、`ctrl` 和 `port` 分别识别为 `ApexGraphHandle`、`ApexNodeID` 和 `ApexPortID`。只有对象类型已知时，才会提示[映射方法][mapping]。

签名中，方括号表示可选参数，省略号表示可变参数或未展开的端口。

```python
ctrl = graph.addNode('ctrl', 'TransformObject')
port = ctrl.port('xform')
```

### Formatting · 格式化

Press `Shift+Alt+F` on Windows to format. Long calls, parameter lists, lists, dictionaries, and parenthesized tuples wrap to one item per line. Set `houdini-apex.formatting.maxLineLength` to change the default limit of 100 characters or to `0` to disable wrapping.

The formatter checks nested expressions separately, preserves strings and comments, and skips files with parse errors.

在 Windows 上按 `Shift+Alt+F` 格式化。超长的函数调用、参数列表、列表、字典和带括号的元组会展开为每行一项。用 `houdini-apex.formatting.maxLineLength` 调整行宽，默认 100 个字符，设为 `0` 可关闭自动换行。

格式化时单独判断嵌套表达式的行宽，保留字符串和注释，跳过有解析错误的文件。

### Limitations · 使用限制

Diagnostics analyze code without running it. Syntax differences between Python and APEX, overloads, and templates can cause false or missed warnings. Verify scripts in Houdini.

Navigation and renaming work only on symbols resolved in the current file. Implicit variables without a declaration cannot be renamed.

静态诊断不会运行脚本。Python 与 APEX 的语法差异、重载和模板可能导致误报或漏报，请在 Houdini 中验证脚本。

导航和重命名仅支持当前文件中能静态识别的符号。未声明的隐式变量无法重命名。

## Development · 开发

Use Node.js 26 and npm 12. Run `npm ci` to install dependencies and `npm test` to run tests. Select **Debug APEX Script** and press F5 to open the sample in the Extension Development Host.

The [client](extension.js) starts the [language server](server.js) over IPC. Other LSP clients can use `node server.js --stdio`.

The [analyzer](analysis.js) rechecks the file after each edit using Lezer’s Python syntax tree and APEX type rules. [Language features](features.js) share scope and symbol data. TextMate handles highlighting.

使用 Node.js 26 和 npm 12。运行 `npm ci` 安装依赖，运行 `npm test` 执行测试。选择 **Debug APEX Script**，按 F5 在扩展开发宿主中打开示例。

[客户端](extension.js) 通过 IPC 启动[语言服务器](server.js)。其他 LSP 客户端可运行 `node server.js --stdio`。

[分析器](analysis.js) 在每次编辑后结合 Lezer Python 语法树和 APEX 类型规则重新分析文件。[语言功能](features.js) 共用作用域和符号数据。TextMate 负责语法高亮。

## Function definitions and data sources · 函数定义与数据源

The server loads [nodesList.json](nodesList.json) at startup. Restart it after editing the file. [methods.json](methods.json) adds aliases, special functions, and overloads.

Use the `apex.` prefix for subnamespaces. The full call `apex.graph.findNode(graph, path)` shows all inputs. In `graph.findNode(path)`, the object supplies the first input.

Run `npm run generate` to rebuild only `methods.json` from SideFX’s [function mappings][mapping], [APEX nodes][nodes], and related language and SOP pages. It leaves `nodesList.json` unchanged.

The index uses Houdini 22.0 documentation. Some suggested methods are inferred from the first input and have not been verified in Houdini.

`T` and `TArray` abbreviate long type lists. See the details for all types and in-place ports. `since` refers to the node’s first supported version, not the alias’s.

[Language reference][language] · [Built-in functions][builtins]

语言服务器启动时读取 [nodesList.json](nodesList.json)，修改后需重启服务。[methods.json](methods.json) 补充别名、特殊函数和重载。

子命名空间需加 `apex.` 前缀。`apex.graph.findNode(graph, path)` 显示全部输入。写成 `graph.findNode(path)` 时，对象本身就是第一个输入。

运行 `npm run generate`，从 SideFX 的[函数映射][mapping]、[APEX 节点][nodes]及相关语言和 SOP 页面重建 `methods.json`，保留 `nodesList.json` 不变。

索引基于 Houdini 22.0 文档。部分候选方法由首个输入推断，未经 Houdini 编译验证。

`T` 和 `TArray` 是长类型列表的简写。详情列出完整类型和原地更新端口。`since` 表示底层节点首次受支持的版本，与脚本别名的引入时间无关。

[语言参考][language] · [内置函数][builtins]

[mapping]: https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptfunctionmappings.html
[nodes]: https://www.sidefx.com/docs/houdini/nodes/apex/index.html
[language]: https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptlanguage.html
[builtins]: https://www.sidefx.com/docs/houdini/character/kinefx/apexscriptfunctions.html

## License · 开源许可

[The Unlicense](LICENSE) allows you to use, modify, and redistribute the original code without attribution, including in commercial and closed-source projects. The AI disclosure is informational only.

Third-party dependencies, SideFX documentation, and node descriptions remain subject to their own licenses and terms.

原创代码采用 [The Unlicense](LICENSE)，可自由使用、修改、商用、闭源及再分发，无需署名。AI 来源说明仅作记录，不是使用条件。

第三方依赖、SideFX 文档和节点说明等内容仍适用各自的许可和使用条款。
