-- Markdown 通用模板。占位符由 lua/config/templates.lua 渲染时替换：
--   {{date}}   YYYY-MM-DD（本地日期）
--   {{title}}  取文件名去扩展名
--   {{time}}   HH:MM
return [[# {{title}}

> 摘要：用一两句话说明本文档目的、适用范围与结论。

## 背景

## 正文

## 要点

- 

## 参考

- 

---
创建：{{date}} {{time}}
]]
