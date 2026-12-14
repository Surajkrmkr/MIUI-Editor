# AI agent start prompt

Paste this into the agent chat, and replace the example values with your own.

```text
Start a theme design session with the theme MCP server.

Week: 3
Wall folder: 2
Designer: Suraj
Batch size: 5
Preview before approval: yes

Before designing, call get_rules and follow the designer's rules.
Use wallpapers from Wall/2 and set workspace.week to "3" and workspace.folder to "2".
Save themes to THEMES/Week3.
For each theme, build it with a preview, show me the lockscreen and home pictures, and wait for my approval before saving the spec. Start the next theme only after approval.
Stop after 5 themes and report what was saved.
```

Running `dart run bin/theme.dart init` in `packages/theme_cli` generates the same prompt with your answers filled in.
