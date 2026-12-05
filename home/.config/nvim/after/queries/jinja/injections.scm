; extends

; Parse all the text outside of template tags as one HTML document
((content) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined))

; YAML frontmatter at the top of the file (range narrowed by frontmatter-range! in init.lua)
((source
  .
  (content) @injection.content)
  (#lua-match? @injection.content "^%-%-%-\n")
  (#frontmatter-range! @injection.content)
  (#set! injection.language "yaml"))
