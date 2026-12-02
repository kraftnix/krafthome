$env.PATH = ($env.PATH | split row (char esep) | prepend $"/home/($env.USER)/.config/carapace/bin")
$env.CARAPACE_BRIDGES = 'zsh,bash'

def --env get-env [name] { $env | get $name }
def --env set-env [name, value] { load-env { $name: $value } }
def --env unset-env [name] { hide-env $name }

let carapace_completer = {|place|
  CARAPACE_LENIENT=1 carapace $place.command.0 nushell ...$place.command | from json
}

$env.config = (
  $env.config
  | upsert completions (
    $env.config.completions
      | default { } external
      | upsert external (
        $env.config.completions.external
        | default true enable
        | default { $carapace_completer } completer
      )
    )
)
