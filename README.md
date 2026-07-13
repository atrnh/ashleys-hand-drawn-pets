# Ashley's Hand-Drawn Pets

A growing collection of hand-drawn animated pets for Codex and the ChatGPT
desktop app. Each pet is packaged as a local custom pet with all standard
activity animations and directional look poses.

## Available pets

### Punpun

An unofficial hand-drawn homage to the simplified bird-like protagonist of
Inio Asano's dark coming-of-age manga
[*Goodnight Punpun* (*Oyasumi Punpun*)](https://www.viz.com/goodnight-punpun).

<table>
  <thead>
    <tr>
      <th>Idle</th>
      <th>Waving</th>
      <th>Running</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><img src="previews/punpun/idle.gif" width="120px" alt="Punpun idle animation"></td>
      <td><img src="previews/punpun/waving.gif" width="120px" alt="Punpun waving animation"></td>
      <td><img src="previews/punpun/running.gif" width="120px" alt="Punpun working animation"></td>
    </tr>
  </tbody>
</table>

Install Punpun without cloning the repository:

```sh
curl -fsSL https://raw.githubusercontent.com/atrnh/ashleys-hand-drawn-pets/main/install-pet.sh | sh -s -- punpun
```

<details>
<summary><strong>See every Punpun animation</strong></summary>

<table>
  <tbody>
    <tr>
      <td align="center"><strong>Idle</strong><br><img src="previews/punpun/idle.gif" width="120px" alt="Punpun idle animation"></td>
      <td align="center"><strong>Running right</strong><br><img src="previews/punpun/running-right.gif" width="120px" alt="Punpun running right animation"></td>
      <td align="center"><strong>Running left</strong><br><img src="previews/punpun/running-left.gif" width="120px" alt="Punpun running left animation"></td>
    </tr>
    <tr>
      <td align="center"><strong>Waving</strong><br><img src="previews/punpun/waving.gif" width="120px" alt="Punpun waving animation"></td>
      <td align="center"><strong>Jumping</strong><br><img src="previews/punpun/jumping.gif" width="120px" alt="Punpun jumping animation"></td>
      <td align="center"><strong>Failed</strong><br><img src="previews/punpun/failed.gif" width="120px" alt="Punpun failed animation"></td>
    </tr>
    <tr>
      <td align="center"><strong>Waiting</strong><br><img src="previews/punpun/waiting.gif" width="120px" alt="Punpun waiting animation"></td>
      <td align="center"><strong>Running</strong><br><img src="previews/punpun/running.gif" width="120px" alt="Punpun working animation"></td>
      <td align="center"><strong>Review</strong><br><img src="previews/punpun/review.gif" width="120px" alt="Punpun review animation"></td>
    </tr>
  </tbody>
</table>

</details>

Use `sh -s -- --force punpun` at the end of the command to replace an existing
installation.

## Install multiple pets

Clone the repository when you want to install every available pet or contribute
to the collection:

```sh
git clone https://github.com/atrnh/ashleys-hand-drawn-pets.git
cd ashleys-hand-drawn-pets
./install.sh
```

The clone-based installer can also install one named pet:

```sh
./install.sh punpun
./install.sh --list          # list available pets
./install.sh --force punpun  # replace an existing Punpun installation
./install.sh --help          # show usage
```

Pets are installed under `${CODEX_HOME:-$HOME/.codex}/pets`. The installer
requires a POSIX-compatible shell; remote installation also requires `curl`.

## Use

In the ChatGPT desktop app, open **Settings > Pets**, select **Refresh**, choose
Punpun, and enter `/pet` to wake it. Custom pets are stored locally and do not
automatically sync to ChatGPT web.

In an interactive Codex CLI session, enter `/pets` or `/pet` to open the pet
picker. Terminal pets require iTerm2 3.6 or later, or another terminal with
Kitty graphics or Sixel support, and are unavailable inside tmux and Zellij.

See the [official Pets documentation](https://learn.chatgpt.com/docs/pets) for
more details.

## Regenerate previews

Preview GIFs are committed so GitHub can display the catalog without a build
step. To regenerate them after adding or changing a pet:

```sh
python3 -m pip install -r requirements-dev.txt
python3 scripts/generate_previews.py
```

Render only one pet with `python3 scripts/generate_previews.py --pet punpun`.
The generator reads each v2 spritesheet directly and writes all nine standard
activity previews beneath `previews/<pet-id>/`.

## License

The repository's scripts and documentation are available under the
[MIT License](LICENSE). Original pet artwork in `pets/` and rendered previews
in `previews/` are available under the
[Creative Commons Attribution-NonCommercial 4.0 International License](LICENSE-ARTWORK.md).
