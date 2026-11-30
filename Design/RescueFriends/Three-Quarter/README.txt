Three-quarter swim poses — November 12, 2026

The user asked for sideways bodies with faces still looking toward the player,
like PuffPuff. This is an additional pose set, not a replacement for the artwork
in Front-and-Profile. All previous SVGs, PNGs and Affinity masters stay intact.

Reef-Friends-Three-Quarter.af is the separate native Affinity master.
Reef-Friends-Three-Quarter.svg is its editable portable vector source sheet.
Sprites contains separate transparent 300 × 300 SVGs for Bailey, Baby Turtle,
Mama Turtle and Seabiscuit. Their original iris colors, black outlines and
character palettes are retained. The tail, fins/flippers, head, eyes and glints
have named groups. data-motion/data-pivot record the native animation joints.

Separate *ThreeQuarter.imageset entries also package the new cropped SVGs.
The game uses these poses by default, with the original front poses still
available through ReefFriendPose.front. The profile assets are also preserved.
There are no automatic pose swaps or crossfades. All current Bailey scenes use
the new continuous pose; the other friends remain reserved for future worlds.

Sources are imported by scripts/import-reef-friend-art.py into ReefFriendPaths
and the separate ThreeQuarter catalog entries.
ReefFriendArtwork draws and animates the vectors using PuffPuff's choreography.
scripts/render-reef-friends.swift produces an eight-second native preview.
Pass --front after the output path to review the preserved front poses.

scripts/make-three-quarter-friends.py records the initial vector construction.
Do not regenerate over subsequent user edits in Affinity.
