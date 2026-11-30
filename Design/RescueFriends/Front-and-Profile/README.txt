Reef friends — front and profile vector recreation

November 12: these poses are preserved. The additional Three-Quarter set in
../Three-Quarter now supplies the default swimming poses in the game, with
sideways bodies and faces still looking toward the player. The front rig and
all profile catalog entries remain available; no original artwork was removed.

Native editable master: Reef-Friends-Front-and-Profile.af
Each pose has named layers for eyes, body, fins, shell and details.
Bailey is the larger clownfish; Bubba is the baby. Barnum is reserved for later.
The baby turtle is smaller with a honey shell; Mama has a broad teal shell and long flippers.
Characters use black outlines. Furniture retains its original soft teal outlines.
The Sprites directory contains separate transparent SVGs at 300 × 300 viewBox coordinates.
2026-11-11 approval: the front-facing sprites from Eye-Colors/Sprites are the
primary game poses. The user rejected profile crossfades. The game now imports
the front SVGs into native named layers in ReefFriendPaths.swift, animated by
ReefFriendArtwork.swift using PuffPuff's shared choreography. Fins/flippers and
their markings move together, eyes blink/glance, and bodies gently breathe.
Bailey uses this continuous pose in the World 2 rescue, map, status badge and
occasional house visits. Travel is a smooth glide between resting places.
No image swapping or circular swimming. Profile artwork stays available for
future authored turns; it is not mixed into the current animation.
The character asset copies are cropped to transparent bounds. Affinity masters
and design exports remain untouched. Baby Turtle, Mama Turtle and Seabiscuit
front/profile pairs are ready for their later worlds and stay out of current
playable scenes.

After exporting approved changes to Eye-Colors/Sprites, regenerate the native
layers with python3 scripts/import-reef-friend-art.py from the project root.
scripts/render-reef-friends.swift renders an eight-second animation review
directly from the native renderer, alongside PuffPuff and at game sizes.
