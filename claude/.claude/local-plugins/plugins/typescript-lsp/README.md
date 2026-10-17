# typescript-lsp (local)

Copy of the `typescript-lsp` entry from `claude-plugins-official`, with one change:
`useSyntaxServer` is set to `never`.

With the default (`auto`), the first `findReferences` right after a file opens is
answered by the syntax server, which only knows the open files. In lernende-notes it
returned 6 references in 1 file instead of 23 in 8. With `never`, the first call is
complete and costs about 2.5 s more, once per session.

Drop this plugin and re-enable `typescript-lsp@claude-plugins-official` once the
official entry ships the option. See
https://github.com/anthropics/claude-plugins-official/issues/1901
