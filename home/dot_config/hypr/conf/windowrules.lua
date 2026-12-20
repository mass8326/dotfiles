-- Bitwarden extension popup from Brave (class contains the extension ID)
hl.window_rule({
  name = "float-bitwarden-brave",
  match = { class = "^brave-nngceckbapebfimnlniiiahkandclblb-.*$" },
  float = true,
})
