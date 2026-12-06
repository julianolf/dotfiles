-- Docs: https://clangd.llvm.org/
return {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders=1",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp" },
  root_markers = {
    {
      "Makefile",
      "CMakeLists.txt",
      "compile_commands.json",
      "compile_flags.txt",
      ".clangd",
    },
    ".git",
  },
}
