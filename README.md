# wow-tofuworld-ackisrecipelist

Ackis Recipe List (ARL) for the World of Warcraft 3.3.5a client (Interface 30300), as shipped to Tofu Worldview players.

- `main`: the addon folder `AckisRecipeList/` exactly as the Tofu client carried it (WoWAce package v2.01-14-gfc58e9f, 2010), byte for byte. No upstream git repository of this build exists, so this commit is the baseline.
- `tofu`: the deployed branch, with Tofu Worldview fixes on top. `git diff main tofu` shows every change.

The Tofu addon pack build reads the `tofu` branch and ships the `AckisRecipeList` folder to every player through the Tofu WoW launcher.

ARL is by Ackis, Torhal, Pompachomp, Zhinjio, and Jim-Bim; see `AckisRecipeList/LICENSE.txt` and the authors listed in `AckisRecipeList/AckisRecipeList.toc`.
