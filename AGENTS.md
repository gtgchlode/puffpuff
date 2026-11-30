# House character reactions — November 24, 2026

Tapping PuffPuff inside his home holds him at the current position and
uses the official geometric puff morph for about one second, then relaxes him.
Repeated taps restart the cancellable hold; leaving/backgrounding clears it.
If he is in bed, keep his reservation and return him to sleep after the puff.
The fish hit target follows the room camera and leaves furniture placement free.
PuffPuff and sleeping guests use clean curved eyelids with no iris/glint slivers.
Small upright Z bubbles drift above actual sleepers, following their positions;
Reduce Motion shows still bubbles and a still, brief puff pose. Guest wandering
and bed occupancy remain independent. These effects never change saves or rewards.
Keep future friends hidden, and preserve all authored eye placement and masters.

# Bud coral — November 23, 2026

This supersedes the mini-board design for fresh attempts. Bud coral replaces all
32 former mini levels, starting at 150; the other special tiles, footprints,
tap allowances, 250-level cap and milestone rewards stay unchanged. Levels
150–151 teach one bud, later boards use two, and 200/220/237/240/247 use three.
There is no separate board, target pattern, numbered sequence or readiness hint.
The small center mark changes from a closed bud to an open flower.

A direct tap opens a closed bud only when every existing orthogonal coral
neighbor is lit BEFORE that tap. Ignore water/pebbles; diagonals do not count.
The bud itself may be lit or unlit. Every tap still sends the ordinary ripple,
even if it cannot open. Open buds stay open while their lights keep toggling.
Win by opening every bud AND lighting every coral. Lighters help light neighbors
but never open buds. An opening costs a tap and cannot be refunded, including
when the second same-coral tap opens it; ordinary undo and zero-tap rules remain.

Schema 36 adds optional budCorals/openedBuds and recording initial/frame state.
Content revision 18 upgrades zero-move mini boards with no purchased hints,
glimpses, lighters or extra taps, including one already entered. Preserve its
attempt/life flags. Played or paid-for attempts/checkpoints retain their exact
mini rules, cells, resources and recordings until Restart or advancing. Legacy UI is a compact compatibility strip. Do not silently reset an
in-progress phone save. Fresh Replay resets buds; Watch your moves displays the
recorded openings. Hints minimize the entire order-dependent solution. Future
Teller shows a final arrangement with the needed bud state. All-held buds remain
solvable with a direct tap even if their ripple changes no lights.

The introduction and World 2 library lesson are free, skippable, unguided practice:
explain the neighbor rule and permanent opening once, accept every legal tap,
and never require a prescribed sequence. New budCoral/budUndoTap local tutorial
keys do not inherit the rejected mini tutorial. Bud lesson badges use a new ID.

Tests/BudSolutions.json records exact routes and openings. Check with
scripts/check-bud-corals.sh, check-mini-patterns.sh (retained compatibility),
check-bloom-layouts.sh, check-bloom-playback.sh, check-future-teller.sh,
check-glow-extension.sh, check-glow-school.sh, check-bloom-lives.sh and
check-glow-path.sh, plus the native iOS build. Independent exhaustive BFS covers
7,680 small-board states. Keep authoring candidates separate until inspected.

# Trail edge and map corrections — November 21, 2026

The Trail button says “Glow.” Keep extra header breathing room (24pt horizontal,
14pt top, 10pt bottom) around rounded screen corners. Render the whole reef canvas
behind horizontal safe areas; translate the live safe container into that canvas
for controls and discoveries. A flat background alone must not fill a side gutter.
Ignore reserved camera regions outside the cove when arranging discoveries.

Clamp local swimming and action poses using PuffPuff's full sprite envelope,
including after resizing. Keep area-transition travel continuous. The movable map
avoids discovery artwork/prices, exits, schools and fold regions at rest. Prefer
clear positions near its selected corner, shrinking when needed with a 48pt touch
width where space permits. Start a drag at the visible resting position and retain
that size until release. Keep the same scene identity, map corner and selection
through folds. No save schema, progression, pricing or reward changes.

Run check-trail-layouts.sh, check-glow-path.sh and iOS/macOS builds. Added regression
coverage for asymmetric safe areas, whole-fish bounds, off-canvas camera exclusions,
corner preference and 960 map placements. Use isolated simulator review saves.

# Adaptive Trail viewport — November 19, 2026

Trail fills the available safe-area width on iPad and wider iPhone windows. Glow
keeps its separate 560-point board limit. Fit the Trail header to content: one row
when it fits, the existing compact two-row arrangement otherwise. Do not branch
or recreate the cove to change layouts; preserve the local swim, selected object,
map corner and reveal state across resizing. World positions and paths follow the
whole viewport while coral, discovery and character artwork grow only modestly.
The mini-map stores its chosen corner rather than pixel offsets, so rotation keeps
it on the same side. Keep the no-footer Trail and existing bottom safe-area clearance.
iPhone supports portrait and both landscape directions; iPad retains all orientations.

No save schema, progression, cost, reward, level or artwork-master change accompanies
this layout pass. Run scripts/check-trail-layouts.sh and check-glow-path.sh, plus
native iOS/macOS builds. The layout check covers every cove at compact, short/wide,
tablet and multitasking sizes, including exits, school spacing, map bounds and travel.
Use isolated simulator fixtures for visual review, never replace a player's save.
Build with Xcode 27.1 or later for the reserved-region APIs; keep iOS 17 and macOS
14 deployment targets. On iOS 27.1+, use live division/occlusion regions and their
margins to keep discoveries, exits, map, school signs and popups clear of a fold.
Keep drawings and hit targets on the same computed positions. Move discovery
clusters together, with smaller artwork only when needed to fit a folded pane.
Measure popup content; cap and scroll it inside one unobstructed pane. Water can
bleed behind horizontal/bottom safe areas, but interactive controls stay inset.
The pure layout check includes 800 folded discovery groups and tall popup bounds.
Xcode 27.2 native iOS/macOS builds pass. Live review passed on iPad portrait/
landscape, compact iPhone portrait/both landscapes, and Duo outer/flat inner/
vertical and horizontal partial folds. Treasure selection survives fold/rotation;
popups move into clear panes; the map retains its corner and still opens there.
Use the dedicated iOS-27-2-iPhone19-4 runtime for the isolated Duo simulator.

# Map-discovered Glow lessons — November 19, 2026

This supersedes the same-day school locations and numbered lesson unlocks below.
Glow school is at Coral crossing (lower), reached after roughly 15 Glow wins:
the shortest path costs 46 Lumes, about 12–16 wins. Shell library is at Shell shelf
(w2-shell-shelf) in World 2. Keep existing route costs and optional spending.
An Explore sign enters/discovers each location for free. Explicit discovery enables
its map book marker and revisit button; merely visiting the cove or completing
Glow levels does not unlock lessons. World 1 teaches rows, 3x3 bottom corrections
and 5x5 endings; World 2 teaches directional ripples, links and mini patterns.
All three lessons at a discovered location are available. Mandatory special-tile
introductions remain separate. Practice stays free and separate from campaign play.

Save format 35 adds optional firstReef.discoveredSchools world IDs. Preserve older
progress without automatically discovering a school. Validate each known school's
visited area; save discovery atomically and roll back access on write failure.
Discovery changes no Lumes, inventory, clearances, world goals or puzzle state.
Run check-glow-school.sh, check-glow-path.sh, check-mini-patterns.sh and the native
build. School checks include actual route pricing, independent discoveries,
persistence, legacy migration, failure rollback and all existing teaching puzzles.

# Glow schools and solving techniques — November 19, 2026

This supersedes the early same-day lesson-library placement and first two lessons.
Optional free lessons live at the Glow school at Lagoon edge (start) and the Shell
library at the World 2 entrance (w2-entry). Both have a book-marked entrance sign
using the approved blank Affinity sign, and a book marker/visit button on that
world's explored map. No extra route, paid clearance, reward, save field or world
gate is added. The Glow header lesson button is removed. Leaving school returns
to the same saved reef; opening lessons pauses underlying gameplay.

The first lessons teach actual solving techniques: Work down the rows after level
4; Fix the bottom row (3x3) after 6; Five-wide endings (5x5) after 20. Directional,
linked and mini-pattern lessons remain after 41/105/149. Guided examples follow
the taught row method, not the shortest-solution hint order. Unguided challenges
accept every legal tap. Another cycles all seven valid bottom patterns for each
size. Reference cards show ON/OFF patterns and top-row correction columns counted
from the left. Then chase down again. Never present this as a universal rule for
shaped boards, special tiles or lighter-held coral. A plain, solvable 4x4 board
needs no bottom correction after chasing; do not apply a 3x3/5x5 table to it.

Lesson state remains disposable, with local practiced badges only. No inventory,
lives, campaign taps, completion flags or rewards change. New technique IDs rows,
bottom and fiveWide don't inherit the old ripples/overlap badges. Run
scripts/check-glow-school.sh and the existing mini-pattern/path checks. Tests cover
all 512 plain 3x3 starts, 256 larger scrambles, all 14 bottom corrections, every
guided route, seven practice variants per size, unlocks and entrance/exit spacing.

# Mini patterns and optional Glow lessons — November 19, 2026

This supersedes the old ordered-color mini-board direction. All 32 authored mini
boards (150–160 and the existing later mini-board levels) use miniPatternMatching.
miniCells is their static four-light ON/OFF target, mapped to miniColorCorals with
matching colors and numbers. Every normal ripple can help. Match all four at once;
miniStep then latches at 1 and stays matched while the player lights the whole reef.
There is no next-color instruction or prescribed opening. Matching spends the usual
tap; that checkpoint cannot be refunded by an immediate second tap. Other undo rules
and the zero-tap block remain. Lighters cannot hold an OFF target on before the match.

Schema 34 and content revision 17 preserve started/completed legacy attempts and
checkpoints, resources and recordings. Only untouched boards, fresh visits and Restart
adopt new targets. Keep the legacy sequence decoder/rules for these retained attempts.
Hints minimize the whole two-stage solution. Future Teller shows the final reef with
the match already completed. Replay shows target/current lights together and pauses
at the matching frame; Play continues. Free replay resets both goals.

Glow lessons are optional and free from the Glow header after completing level 4.
Unlock ripples/overlap/directions/links/pattern after levels 4/10/41/105/149. Each has a
guided example and an unguided challenge. Use isolated puzzle values, never inventory,
lives, rewards or campaign saves. Local practiced badges use puffpuff.strategy.finished;
Debug reset clears them. A new miniPattern tutorial preference lets existing players
see the redesigned introduction. The numbered level 150 remains a normal puzzle.

Tests/MiniPatternSolutions.json records exact routes and counts. Independent BFS checks
20,160 starting states/targets and three rule combinations against the production
solver. Run scripts/check-mini-patterns.sh with layout, playback and Future Teller
checks. scripts/make-mini-patterns.swift writes candidate JSON/audit to explicit output
paths; inspect before replacing authored content. Earlier level-generation scripts
predate this revision: preserve these approved mini targets if authoring later levels.

# Direct house interaction — November 15, 2026

Room furniture uses tap to interact and press-and-hold/drag to move; releasing a
valid placement saves it. Rug and heart chandelier are ordinary free owned items,
with the same crate placement/storage controls, never visibility switches. Their
editable Affinity masters remain in Design/CoralHome/Modular-Room. Windows are fixed.
Keep legacy hiddenDecorations readable as stored furniture. Optional decorationPlacements
stores new positions without changing purchases, balances or puzzle/trail progress.
The shellSeat saved ID now displays Shell bed. Tapping an available bed makes
PuffPuff swim to its cushion and lie down with closed eyes. A reservation covers
approach and rest for either PuffPuff or a visiting friend; never evict a friend by
tapping the bed. Guests choose bed visits on their own wander schedule. Moving or
storing the bed releases occupancy, and tapping elsewhere gets PuffPuff up. These
are presentation interactions with no rewards. Keep unavailable future friends hidden.

# Life refill Live Activity — November 10, 2026

Natural lives refill every 10 minutes up to five. Preserve an existing saved
nextLifeAt deadline, including an older five-minute deadline; subsequent intervals
use ten minutes. No save-schema change, reset, extra grants or changes to losses.
iOS 17+ has a local ActivityKit/WidgetKit extension for Dynamic Island and Lock
Screen. It shows the saved next-life countdown and PuffPuff with the custom heart
when ready. Use approved PipPaths, not new character artwork. Full/overflow balances
and active unlimited lives hide the activity. Respect system settings and dismissal.
Only committed state drives the activity; failed/blocked saves cannot show a new
grant. The widget never reads or writes the game save. No push server, background
timer entitlement or notification permission. iOS controls stale-state redraw while
suspended; the system countdown stops at zero. Reconcile elapsed refills through
the existing save logic when active. macOS 14 remains supported without ActivityKit.

# App Store title — November 9, 2026

The exact App Store listing title is **PuffPuff: Glow Puzzle**. This is a store-only name.
Keep home-screen, pause and Settings labels as puffpuff; the character remains PuffPuff.
Do not rename the Xcode project/scheme, bundle ID, save keys or in-game screens.
APP_STORE_METADATA.txt records the listing name; changing it does not update Apple automatically.

# Storm restoration and Bailey — November 7, 2026

World 1 remains The Faded Garden: a storm damaged the reef and dimmed its coral.
PuffPuff relights three gardens and his cottage to make it livable again. Its goal
is an outlined mystery house with a question mark, then a check when restored.
Tap goals to read the short story. No visible Bubba name/fish target in World 1.
House visits unlock after restoring home; grandfather any existing owned furniture.
The shop still requires completed World 1. Treasure and furniture stay optional.

World 2 The Hidden Reef is a search for Bailey (the clownfish previously called
Bubba), like World 1's search for the cottage. After World 1 is complete, PuffPuff
can explore its shell-shelf/kelp-pocket fork, backtrack, and tap free shell clues
for short thought-bubble hints toward Bailey. The clues are not a checklist. Both
trails share the existing saved exploration and Lume costs; preserve all prior
progress. Use the Three-Quarter layers for Bailey, articulated like
PuffPuff with continuous fin, eye and body motion; do not swap/crossfade profiles. Turtle
reunion and Seabiscuit move to later planned worlds; only the first two worlds are
playable.
Never ship draft friend artwork before the user approves it, or rename the official
PuffPuff. Old Affinity layer names remain intact while the user edits the drafts.

Preserve all saved progress: bubbaRescued is a legacy serialized key now read as
hasRestoredHome, and home:2 keeps its existing paid credit/cost. This does not award
any future Bailey rescue. No new save schema or costs. Three garden IDs stay as food.

Unrestored scenery is pale, chipped, drooping and silted. Paths begin dark, matte and low-glint, then brighten as their cove is restored. Each paid patch restores
its own colors, shape and gentle motion; no whole-cove instant restoration. Darkness
and price/readability remain. The same saved lighting/finite reveal clock animates
restoration and honors Reduce Motion. Design/Trail/Reef-Restoration.svg/.af/.png
is the editable style study, derived from existing faceless coral paths.

# Everyone gets beta tools — November 7, 2026

The user explicitly wants everyone using current builds to have Debug. Both Debug
and Release define PUFFPUFF_BETA_TOOLS; the normal Release archive enables Settings
Debug refills, Debug levels and Restart everything immediately, without StoreKit,
network, receipts or account state. Keep Release optimization; do not add DEBUG to
Release. Permission is build-derived, never saved. Existing reset confirmation,
backup and save-failure protections remain. No new artwork or gameplay migration.
Remove PUFFPUFF_BETA_TOOLS from Release before a future public App Store launch;
without it the existing verified-sandbox runtime gate remains. This supersedes the
older sandbox-only TestFlight instructions. Build 2026110701 is the first fixed beta.
An already-uploaded TestFlight build cannot be changed; distribute a fresh archive.

Character name: **PuffPuff**, exactly (not Puffpuff or Puff Puff). Use this in game copy and accessibility labels. Keep existing bundle IDs, file paths, saved keys and separately chosen store/home-screen labels unchanged.

# Expanded house — November 7, 2026

House navigation uses symbols only: enter/leave doorway, map to Trail, shell-awning
shop, and a furniture crate for owned items. The shop unlocks only when World 1 is
complete; gate both the UI and purchase API. Existing owned furniture stays usable
before that point. The crate never mixes in unowned items. Keep short item titles
and placement/error guidance only when needed. House-Controls.af/.svg/.png are in
Design/CoralHome. Screen-reader labels remain descriptive.


The house is an explorable room, not a fixed furnished thumbnail. Tap to swim; idle
PuffPuff wanders gently. Use the room/window/nook/coral symbols or pinch/drag to view it.
One continuous swim starts from the current visible position, including retargeting.
Reduce Motion settles movement; backgrounding stops it. Character drafts remain excluded.

Owned furniture can be moved, flipped or put away for free. Tap/drag a placement
preview, then Place saves it; Cancel/Outside/Trail abandon only that preview. Stored
items stay owned and can be placed again without buying. Furniture actions: rest in
the shell seat, toggle the pearl lantern, swim over and play with coral bubbles.
No interaction grants resources or changes puzzles/trail goals. Existing one-time
purchase prices remain 12/18/15 Lumes. Purchases and arrangements roll back on save failure.

Format31 adds optional homeRoom (normalized placements, flip flags and lantern state).
Old owned furniture uses default spots; absent/stored placements remain distinct.
Reject unowned/unknown/non-finite/outside/overlapping placement without changing anything.
Controls stay outside the room camera in a bounded scrolling tray. New editable room:
Design/CoralHome/Coral-Cottage-Spacious-Room.af, matching SVG/PNG. Original exterior,
older interiors and all user-editable rescue-character drafts remain preserved.

# Character artwork approval — November 11, 2026

November 21 linework cleanup: latest editable master is
Design/RescueFriends/Three-Quarter/Linework-Refined/Reef-Friends-Refined-Linework.af,
with matching SVG, individual sprites, previews and untouched user-edit source.
The live Affinity edits are authoritative: preserve Bailey, Mama Turtle and
Seabiscuit's adjusted eye positions/sizes. Baby Turtle's face was separately
repaired at the user's request. Body/tail bands and shell details use vector
clips beneath continuous outer ink; highlights must not cross silhouettes.
Keep these clips in native rendering and preserve named swim joints/pivots.
Closed blinks blend to smooth lid curves instead of flattened iris/glint slivers.
Default app sprites remain in Three-Quarter/Sprites; import with
scripts/import-reef-friend-art.py. Do not rerun the original pose generator over
these refinements. Earlier front/profile/three-quarter masters remain intact.

November 12 update: the user requested an additional three-quarter pose set,
sideways bodies with both eyes looking toward the player like PuffPuff. Use
Design/RescueFriends/Three-Quarter/Sprites as the default swimming artwork.
Preserve every earlier front/profile SVG, PNG, catalog asset and Affinity master.
ReefFriendPose.front retains the original front rig; do not swap poses mid-swim.
The new pose groups carry named motion joints so their markings stay attached.
Match companion outline weight to PuffPuff in screen space, independent of each
sprite's crop/size. ReefFriendSprite.outlineReferenceWidth receives PuffPuff's
canvas width in companion scenes (including camera scale). The renderer reads
his authored body stroke; keep the originals and black friend outlines intact.
House guests roam independently through room coordinates on their own random
swim/rest schedule. Never derive guest targets or timing from PuffPuff's swims,
position, idle timer, taps, camera focus or furniture selection. ReefGuestSwim is
presentation state only. Mirror the same three-quarter rig to face left/right,
retaining that direction at rest; do not use profile swaps or a zero-width flip.
Pause/backgrounding and Reduce Motion settle guests at their visible positions.
The old front-only direction below is superseded by this three-quarter default.

The user approved the selected front/profile character sprites in
Design/RescueFriends/Front-and-Profile/Eye-Colors/Sprites. The user rejected the
front/profile crossfades and whole-image floating. Use continuous front-facing
native layers with attached fins/flippers, blinking eyes, glances and subtle
breathing, following PipRenderer/PipChoreography. ReefFriendArtwork.swift supplies
the shared motion; scripts/import-reef-friend-art.py imports the approved SVGs.
Travel uses eased glides with rests, never an orbit or a pose-image cutaway.
Bailey can appear in the
playable Hidden Reef and sometimes swim alongside PuffPuff at home after rescue.
Keep Bailey's rescue animation moving away from the discovery cove. Do not invent
Bailey's interaction sayings until the user chooses them. Baby Turtle, Mama Turtle
and Seabiscuit stay hidden until their later worlds are playable. Keep using the
shared friend swim treatment and preserve vulture-fish art. Do not alter Affinity
masters. Reef-Friends-Family-Draft.af remains unapproved draft art.

# Reef rescue and home — November 7, 2026

Latest direction supersedes older snack/home and golf notes below.
Store listing: PuffPuff: Glow Puzzle. Pause/settings title: puffpuff. Homescreen stays puffpuff.
World 1 The Faded Garden: relight three coral gardens and rescue Bubba the clownfish.
World 2 The Deep Blue: awaken coral lights and reunite a baby turtle with its mom.
World 3 The Kelp Maze: light a safe kelp route and rescue Seabiscuit the seahorse.
Required-world pacing targets: 50–100 / 75–125 / 100–150 Glow wins; optional treasure and house purchases are extra. Only World 1 is implemented. Future worlds stay visibly coming later.
The old food IDs/serialized set now preserve the three garden restorations. home:2 is the paid Bubba rescue. Schema 30 credits old home visits as rescues without charging again; preserves puzzle, balances, opened finds and golf history.
Puffpuff has a separate coral cottage with an enterable interior. Rescued Bubba visits. Three optional one-time furnishings cost Lumes, save atomically, and never gate rescue/progression. Keep the existing official fish and cottage masters unchanged. New named vector layers are in Design/RescueFriends. The current master is Reef-Friends-Color-Study.af; match the official Puffpuff outlines and expressive faces, with distinct character palettes and subtle eye variations. Keep earlier sheets as concept history.

# puffpuff project guidance

## Current direction — November 7, 2026

App Store listing title: PuffPuff: Glow Puzzle. Homescreen label: puffpuff.
Puzzle mode: Glow. Currency: Lumes. Keep internal Bloom/glow names, bundle IDs and serialized keys stable so existing saves continue working.

Golf is reserved for a separate future game. The live app has no bonus putt, kelp/enemy challenge, golf playground, golf inventory controls or golf reward drops. Spending Lumes clears obstacles and opens finds. Three snacks plus home complete the trail and unlock progression; optional exploration remains open afterward. Only the first trail is playable. Keep the no-footer layout.

Base prices of 8–24 Lumes replace the old 4× mini-challenge bypass prices. The cheapest required route is 200 Lumes (50–67 Glow wins at 3–4 per win); a straightforward route is 222. Optional discoveries add cost. New supply caches award hints/lighters and clearing rewards are puzzle supplies. Preserve already-opened finds without re-awarding replacements.

Save format 29 preserves boards, checkpoints, balances, reveals and legacy golf history; completed trails unlock immediately without a golf claim. Legacy golf models remain for decoding/validation only. All editable art stays in Design. Golf-only screens and experiments are under Archive/Golf, excluded from the target except the shared icon drawing catalogue. The full pre-split source, assets, tests and Affinity masters are verified in /Users/gtgchlode/code/puffpuff-golf/puffpuff-golf-source-2026-11-07.zip, with a SHA256 manifest.

These current rules supersede historical golf and naming notes below. Use scripts/check-glow-path.sh for the new path/migration rules plus the existing puzzle/lives/playback/Future Teller/testing-access checks. The older golf-specific checks are historical and retained with the golf archive.

Coral artwork must have no faces. Keep product copy sparse: no decorative subtitles, slogans, or repeated instructions. Keep short guidance when it teaches a new rule, explains a cost, or communicates an error. The user selected Lagoon: sunlit mint water, warm sand, organic sea-glass pebbles, and dark teal type. Refine this direction. Keep Honey Puffs low, wide and ruffled, with no tall central stalk. Chalkboard SE is the fixed app typeface, using regular and bold weights with Dynamic Type scaling. Settings has no font picker; old typeface preferences are ignored.

Before adding new gameplay mechanics, tile types, power-ups, or difficulty features, read `MECHANICS_CHECKLIST.md` in this directory. The user requested that these ideas be consulted when the app needs something new.

Treat unchecked items as a design backlog. Consult them during relevant feature work; implement them when that work calls for them. Protective covers are future board-supplied mechanics, not prizes; follow the latest cover rules below.

Keep the checklist current as decisions are made. Mark an idea implemented only when it is present in the app, and resolve the listed rule questions before implementing the affected mechanic.

## Mac preview builds and save identity

Build Mac previews with `bash scripts/build-mac-preview.sh`. Keep bundle ID `com.puffpuffreef.prototype` and the enabled app sandbox. Local ad-hoc signing applies the sandbox without Apple credentials. Never distribute a Mac preview built with `CODE_SIGNING_ALLOWED=NO`: it reads a different Application Support/UserDefaults location and previously made the user's patch-15 game appear to reset to patch 2.

The canonical Mac save is inside `~/Library/Containers/com.puffpuffreef.prototype/Data/Library/Application Support/puffpuff/`. The app imports its original sandboxed `PuffPuffReef.native.v1` defaults automatically. Do not copy saves between the Mac, an unsigned build, and the iPhone simulator or choose a save by the highest level number. Preserve originals during any recovery.

Before replacing the delivered Mac app, quit it and preserve the previous app under the workspace's `work/` directory. Copy the signed build without resource forks or extended attributes (`ditto --norsrc --noextattr`), verify its signature and sandbox entitlement, then reopen the delivered app and confirm it resumes the same board and resources. A freshly built preview should never silently start a new save for an existing player.

## Home, pause, and temporary level picker

Trail is Home. Launch into the saved close-up cove with a clear Bloom button in its heading. Bloom resumes the exact board; Pause → Home returns to Trail. Keep the quest world visible instead of a separate game-choice menu. No bottom navigation toolbar. Pause blocks input and freezes decorative clocks; a Trail swim settles at its saved destination. Keep Glow/shot balances in Pause, lives only in Bloom and Settings, and save-attention notices intact.

Settings → Debug levels provides Start from beginning and Start from level (typed 1–185), compiled only with DEBUG. The normal Trail → Bloom button resumes directly. Same-level choices resume an unfinished board; explicitly choosing a completed level in the debug picker starts a fresh replay and retains the original checkpoint. Jumps retain the original checkpoint; replacing a disposable replay is abandonment. Preserve original board, resources and Trail data. Normal progression stops after 185. Never erase legacy progress above 60.

## Bloom completion

Use the golden coral animation and happy Puff Puff to communicate the win. Do not write Bloomed or add a separate completion card. Show the total Glow earned (3 normally, 4 including a pearl) and any earned extras inside translucent bubbles. They rise over the board during the fish swim, then dock beside the taps-left counter; do not preview the pearl target in a gameplay footer. Rendering never awards resources. Keep Next patch and Home. Resource balances still update normally. A fresh win plays one finite victory swim over the board using the official fish: four varied gentle swims (wiggle, swoop, bob and drift) for easier classic/pearl patches, a lap for stone/current/5×5 patches, and a bubble spin for star/mixed or high pearl-target patches. The shared coral completion clock drives the swim; it never grants rewards. Use one continuous fish layer across the header and board. Geometry anchors locate the real header resting frame and coral board in the same scrolling content. A 0.25-second departure leads into the swim, followed by a 0.5-second curved return with zero endpoint velocity. The existing swims are 50% shorter: wiggle/swoop/lap/spin last 2.05/2.25/2.65/3.25 seconds; bob/drift last 2.1/2.15 seconds. Match the exact header body anchor, size, rotation and happy pose; never fade out, swap fish views or teleport back. The shared ocean phase continues fins, eyes and breathing throughout and after arrival. Only bubble effects fade. The finite celebration clock lives in BloomView and also drives the coral ripple. Pause freezes it, Reduce Motion skips travel, and reopening a completed board does not replay it. After a fully watched swim, Next starts a 1.1-second geometric inflation in the header; skipping ahead goes directly to the puffed playing pose. Use the finite playback time to detect completion, so time spent paused does not count. Settings has a persistent Celebration animations switch (`puffpuff.celebrationAnimations`), default on. Turning it off cancels the fish swim/reinflation without suppressing the coral completion effect or earned bonus labels; re-enabling it never replays an old win. Tapping the header fish during play blows a short burst of little bubbles without changing taps, resources or the board. Its finite clock pauses with the game; Reduce Motion suppresses the burst.

## Hint power-ups

Show the hint + and refill choices only at zero hints; hide the panel immediately after any grant. The refill API also rejects positive inventories. Hints are consumable; consult `MECHANICS_CHECKLIST.md` for reward and spending rules. Keep tutorial guidance free. Save the inventory debit together with the revealed move, and never charge twice for the same active reveal. Purchase and ad choices remain free offline previews until a real payment/ad integration is explicitly requested. Preserve the existing board while showing refill controls. The selected hint has a thick luminous golden ring with a pale core, amber contrast rim and soft four-second breathing halo. Use the shared ocean clock; Reduce Motion keeps a steady glow. Highlight only the one coral to tap. Never show dotted neighbor previews, and pebbles never get hint styling. Hint text must not truncate to an ellipsis; let the controls use two rows on narrow screens.

## Appearance

Keep both Lagoon (light) and Deep Sea (dark) available. Deep Sea uses abyssal teal water, subtle cyan light and warm coral; it must cover gameplay, the trail, overlays and menus. Use semantic adaptive colors for readable text, surfaces and inactive pebbles. Appearance is a separate local preference (`puffpuff.appearance`), never a gameplay/save reset. Preserve the matte, still treatment of pebble tiles in both modes.

## Puff Puff and puzzle readability

The user's edited `Design/PuffPuff/PuffPuff-Official.af` is the official character master. `PuffPuff-Official.svg` is its direct Affinity export; preserve those exact shapes, proportions, tail, fin placement and facial details. Earlier numbered poses are concept history, not the source of truth. Do not redraw or regenerate the official master from an old procedural design.

Use the round, puffed pose during Bloom play, then gently deflate to the elongated happy pose on completion. The large far-left fan is the tail in both poses; the two smaller ribbed fans are the side fins. `scripts/import-puffpuff-art.py` converts the official SVG into native layers in `Art/PipPaths.swift`. `PipView` adds animation relative to the approved resting poses. Reuse the existing Rossark-derived clock and honor Reduce Motion. The corals still have no faces.

Remove only the circular tile perimeter (including the membrane border and coral hover rim). Preserve the original coral colors, contrasting veins/dots, subtle shadow/glow, watery interior and small lit sparkle. Do not wash the coral fill toward its highlight color: that hides the details. Keep the separate targeted gold hint halo. Unlit coral stays still and muted; pebbles remain grey and noninteractive. The dedicated Undo button was intentionally removed; immediately tapping the same coral again can still reverse its last counted tap, as documented below. Keep Restart, and consult the mechanics checklist for the more generous tap budgets. Apply future budget changes to both the active board and bloomResumePuzzle without erasing the player’s attempt.

## First Trail prototype

During debugging, Settings → Debug refills expands to show repeatable +25 Glow, +5 shots, +3 hints, +5 lives, +3 lighters one 15-minute boost and +3 current changers with current balances. Settings is available from Home and Pause; keep debug refill controls off gameplay screens so they match the player-facing layout. Both the refill UI and grant API are compiled only with DEBUG. Gameplay stays paused while settings are open; opening Pause settles travel at its already saved destination. Allow refills from this paused settings screen, but disable them for a blocked save. Save each grant atomically and roll back on failure. These are free inventory additions, not purchase/ad records or quest completion. Keep food, discoveries, clearances, bonus state and Bloom boards unchanged.

Only Sunbeam Bay is playable while we refine it. Exploration comes first: choose unknown branches, gather three snacks, find home and backtrack freely. Reached stops reveal the next choices; question marks hide what waits ahead. Each area has four original local hiding places; eight areas also have a one-time shot chest. A paid tap uncovers a passage, coral or supply. Finding the passage reveals onward exit arrows; already visited neighbors remain available for retreat. Traveling between revealed areas is free. Clearing sand also opens the central shortcut. Home requires the food goal and costs no shot.

Three optional chests grant mint +1 hint/+2 lives, coral +2 shots/+1 lighter, and gold +2 hints/one immediately active 15-minute unlimited-lives boost with a life refill once. Unopened chests have kelp/fish/sand barriers costing 3/5/4 Glow; first discovery is free, then a paid tap opens the chest and grants contents atomically. Previously opened chests stay open; the new extra items are credited once on format-11 migration. Chests grant supplies; optional side excursions improve the putting route. After finding home, the player can continue exploring or start a bonus round on a separate compact fairway. Its obstacles share the quest’s clearance IDs, not its branching geometry. Paid clearances remain absent from golf. Pull back from Puff Puff opposite the intended direction; drag distance controls strength and inflation, release launches. Three currents sit just past the main bends and steer along the next leg with a meaningful one-time push per shot. Tap a current to inspect eight directions, then explicitly spend one collected changer to redirect it; inspection and unchanged directions are free. Adjustments persist through retries, exploration and relaunches. The course uses fixed-step bank-shot physics. Attempts allow six putts, but reaching home in four or fewer is required to unlock the next reef. A five- or six-putt finish gives no reward or progress; one to three putts earn optional higher rewards. Retry freely; the best qualifying score persists across retries and rewards never stack. Collection requires the current round to qualify, so an earlier better score cannot rescue a failed attempt. Collect atomically grants one best set and unlocks the next world, which is not playable yet. Claimed rounds cannot be farmed.

Reward sets for 1/2/3/4/5–6 putts are respectively 12/10/8/5/0 Glow, 3/3/2/1/0 shots, and 3/2/1/1/0 hints. Par (four) unlocks with the base reward; one to three putts earn optional higher rewards. These are prototype tuning values. Each valid putt spends one collected inventory shot; six putts remain the maximum per attempt. Zero stock pauses putting until the player collects more. Retrying does not refund shots. Keep the reward ladder accessible through the gift icon. Exploration is the main Trail activity; do not add extra aim/power/launch controls.

Save format 18, Trail layout revision 3 and bonus course revision 4 persist discovered stops, current location, the bonus attempt, best score, claim flag and next-world unlock. Course migration preserves strokes, best score, claim, balances and custom current directions; old default currents adapt to the new bends. Older Trail layouts map to the nearest authored stop and retain earned food, treasure, paid clearances, old shot history, all Bloom data and balances. Keep both preview builds on com.puffpuffreef.prototype to retain their existing saves, using build overrides when the project's bundle identifier differs. Do not change the user's Xcode signing settings. Each action saves costs and final state atomically before animation, with rollback on failure. Pause/backgrounding settles at the saved destination. Keep Mac and simulator saves separate.

Exploration is a close-up quest through individual coves, not a course overview. ReefCoveView uses the existing graph as saved area connectivity and displays four local hiding places with official artwork. Puff Puff swims into each close-up area. Bubble arrows show connected choices only after uncovering its passage, plus known neighbors for retreat; unknown destinations say Explore. Use broad sandy glades, planted coral and kelp rather than outlined golf lanes. Keep copy sparse and the current area name in the heading. The saved location restores the same area, without a save migration or new quest rewards. Pause/backgrounding settles at the saved destination; Reduce Motion skips camera travel.

A little folded nautical chart occupies exploration's upper-left corner. Its zigzag paper silhouette, dark outline and fold creases distinguish it from reef obstacles; retain cream/teal colors and the expand cue. Reserve that corner when placing exit arrows. It charts only visited places and active connections whose endpoints are both visited; never use visibleIDs or the full golf renderer to reveal unknown places. Fit the chart to explored bounds and use the official happy Puff Puff with a soft gold halo at the current position, in both the small and expanded map. Shadowy routes are dark on the map; lit routes and coral beds are warm. Tap to expand a large map with the existing landmark art; tapping a visited landmark selects its name/status, without travelling or spending anything. The map uses existing saved discovery data, with no save-format change. Opening it pauses the scene and settles any in-flight swim at its already saved destination; closing resumes the scene. Keep Lagoon and Deep Sea readable.

Bloom-earned Glow lights the reef locally when a hiding place is uncovered. Each of the four objects has its own saved light pool; unopened pockets remain deeply shadowed, even inside a visited area. The small halo follows Puff Puff without permanently lighting water. Spending Glow fades the barrier, awakens nearby coral, and opens that pool of light. Returning preserves paid light through coveSearches. Map routes reflect whether their endpoints have any paid reveals. Do not mark unknown places explored because light reaches them. Reduce Motion applies the final state immediately; pausing settles to the saved result. No new save version or charge.

Bonus golf fits its whole fairway on screen, with the tee and home visible together. Keep the reward ladder collapsed initially, available through the gift button. Opening Trail defaults to close-up exploration (except an already collected bonus); Bonus putt resumes an existing attempt, while Retry explicitly starts a fresh one. Keep hit areas at least 44 points. Use the adaptive Lagoon/Deep Sea palette and organic controls. Timed Bloom lives and a stored 15-minute unlimited-lives boost are implemented; unlimited taps remains backlog.

`Design/Trail/First-Reef-Art.af` is the new editable Affinity master for kelp, sand, enemy fish, food and mint/coral/gold chests (closed and open). The matching SVG and native TrailArt paths share the same base geometry. Native Affinity paths give the scavenger school bare russet heads, narrow wary eyes, hooked bills and ragged mantles. Animate tail, fins, gills, blinking, glances, breathing and a slight body roll with the shared ReefMotion/PipChoreography loop. Keep the school loosely clustered as fish paddle and drift by a few pixels on independent current arcs; a scare sends them darting outward without circling. Preserve the user-editable Affinity master and later user edits. Clearing the main Kelp grove gate reveals a trampled shell-roof home clue; the first reef is a search for PuffPuff’s home. Kelp fronds, their leaves and veins move together around individual root pivots, with staggered 8- and 12-second currents; the roots and sand stay still. Lit Bloom coral has a small rooted bend, branch sway and breathing motion. Sleepy coral and pebbles stay still. Both use the shared 48-second ocean clock with matching loop endpoints and no new timers; Reduce Motion disables motion, pause freezes it.

`Design/CoralHome/Coral-Cottage.af` is the editable house master; the matching SVG and native `CoralHomeArt.swift` contain the same 52 layers. Respect later user edits to this master. The current generated SVG/native geometry comes from `scripts/make-coral-home.py`.

Inflation uses matching vector contours, with geometric collapse for details that appear in only one pose and a smile-to-pucker mouth correspondence. Never reintroduce an opacity crossfade for the poses. Both approved endpoint poses remain exact. `scripts/import-puffpuff-art.py` validates correspondence and fails if future edited paths need a new mapping.

Trail direction and clearance labels need generous breathing room. Use the full membrane shape with padding on all sides, rather than a tight ellipse that cuts into the words. Allow space for the larger labels when placing exits near scene edges.

Idle paid Trail markers show only the Glow key and price over the obstacle. Hidden hint, lives, lighter and current-changer gifts have a floating marker with no obstacle drawn underneath. Tapping a marker swims Puff Puff beside it and opens a compact explanation (Clear kelp, Sweep sand, Scare off fish, or Uncover a gift) plus an explicit Spend button. Inspection/cancel is free; only confirmation uses the existing atomic reveal transaction. Open-water taps freely swim Puff Puff locally, without changing the saved quest destination or revealing anything. Keep official vector endpoints intact. Fish barriers trigger a short geometric puff and fleeing school; food reveals fly to his mouth with a small chew and crumbs before the snack progress animation. Finite playback honors Pause and Reduce Motion.

## Shaped Bloom reefs

Vary board shapes and tile types independently. New mechanics join the available mix; never make each addition mandatory on every later board. Familiar squares and plain coral-only boards keep returning, with occasional selected combinations. From level 27 onward, interleave 6 square boards with 13 boards using actual open-water gaps through level 45: rounded reefs, clipped shores, fans, shelves, coves, ribbons, diamonds and arches. Levels 1–26 retain their authored layouts. `scripts/make-bloom-shapes.py` deterministically authors levels 27–45, leaving later drafts untouched, from legal reverse taps and computes their shortest solutions within the existing generous tap limits and pearl targets. Level 27 introduces the shape with a three-tap solution and one short explanation. Keep the planted coral connected and the same orthogonal/horizontal/vertical/star adjacency; never skip over a missing slot to reach another coral. Gaps have no art, hint, input target, win requirement or accessibility element; they are distinct from visible resting pebbles. The translucent bed follows the footprint.

`CoralPuzzle.gaps` is optional for older saved boards. Save format 10 prevents an older app from silently ignoring gaps or vertical tap rules. Content revision 7 updates only untouched level-27–45 boards to their new shape or tile selection. Pebbles, horizontal currents, vertical currents and stars each recur selectively after their introduction; all three appear together only occasionally. Preserve any active or checkpoint board with moves, hint reveals, extra taps or completion exactly; Restart or a fresh visit loads the new layout. Budget updates still keep the player's attempt. Keep resources, earned bonuses, completed levels and Trail progress unchanged.

## Up/down coral and standalone tutorials

Up/down coral flips itself and the immediately adjacent coral above and below. It never reaches sideways, diagonally, across open water, or through a pebble. Other coral can still affect it normally. Use the centered ↕ icon in both lit and sleepy states, with an accessible up-and-down label. `CoralPuzzle.verticals` is optional for old saves; include it in hints, validation, authored solutions and content migration. Levels 36, 37 and 38 have one, one and two vertical tiles respectively, with three legal introductions that use the new tile. It returns at 45 and remains available for selective use indefinitely in later designs; do not retire it after the introduction or require it everywhere. Keep ordinary coral and familiar shapes in the mix.

New mechanics may have short, unnumbered practices. The vertical practice opens before the player's first board containing vertical coral, uses local demonstration state only, and spends/grants nothing. One tap shows the center, above and below changing while side neighbors stay as they were. Skip/Play or dismissal records the local `puffpuff.tutorial.verticalCoral` preference. Pebbles (21), open-water gaps (27) and left/right coral (41) also get one free practice before their first appearance, using `puffpuff.tutorial.pebbles`, `puffpuff.tutorial.gaps` and `puffpuff.tutorial.horizontalCoral`. Each practice pauses gameplay and uses isolated demo state. The practices are unnumbered; the numbered levels remain regular puzzles with normal rewards. Debug reset clears these tutorial preferences. Respect Reduce Motion.

## Directional coral artwork

`Design/Corals/Directional-Corals.af` is the native Affinity master for two new faceless species: seafoam Tide Spires (tall, upright forks) for vertical tiles, and apricot Drift Shelf (wide branching crown) for horizontal tiles. Matching portable sheet and individual `tideSpires.svg` / `driftShelf.svg` preserve editable curves. Native geometry is the marked extension in CoralPaths.swift, generated by scripts/make-directional-corals.py; preserve later user edits to the Affinity master. Existing Coral-Garden assets remain unchanged.

CoralCell chooses these species only from the vertical/current rule flags; ordinary tiles keep their three decorative species. Both opposing-arrow icons sit exactly at the center of the tile, over a small organic teal bubble, readable when lit, sleepy, hinted or complete. Star markers stay in their corner. Use the established shared coral sway, still sleepy state, Reduce Motion and completion colors. This is artwork only; no level, tap-rule, resource or save changes.

## Bloom lives, lighters and Trail progress

Lives are loss-only (October 27 update): starting and winning cost nothing. Lose one when an unfinished attempt runs out of taps, is restarted or is discarded. Persist `lifeLossHandled` so continuing with more moves and failing/restarting again never double-charges that attempt. Returning to Trail, pausing and reopening keep the board and cost nothing. Debug jumps that preserve a checkpoint do not abandon it; discarding a replay does. Start with 5 lives, refill one every 5 minutes up to 5; gifts may exceed 5. A new attempt needs a positive balance or unlimited boost, but an already started board remains playable at zero. Restart after losing the last life creates a waiting board. Wins can continue indefinitely without losing lives.

Save format 12 preserves format-11 balances and marks already prepaid/grandfathered attempts handled, avoiding a second debit. New attempts have no upfront debit. Preserve atomic writes/rollback. Restart is labelled only Restart; tapping opens Are you sure? with the live count and a -1 icon when applicable. At zero, the restart-sheet ad grants 1 life and restarts in one saved transaction. The separate Lives & boosts sheet grants 3 lives without restarting. Both are explicitly free offline previews until a real rewarded-ad integration is requested.

Normal unlimited-lives gifts activate immediately and refill lives to at least five, preserving overflow. A much rarer saved boost can be activated in Bloom/Settings → Lives & boosts, with the same refill. Each lasts 15 real-time minutes, including time away; stacking extends expiry. A current or new attempt protected by a boost remains protected through its end. Debug refills remain Settings-only. Do not restore redundant explanatory subtitles or routine reward footers.

A lighter consumes one item to turn one sleepy coral on and hold it on for the attempt, with no tap cost or neighbor changes. Its own tile can still be tapped to affect neighbors. Filter held-on targets from pulses and the hint solver so the puzzle remains solvable. Pebbles/gaps/lit tiles cannot consume it. Cancel is free. Restart removes the protection without refunding the item; save/checkpoints retain it. Completion from a lighter uses the normal reward transaction once.

Trail food/chest counts are small tappable progress bars. A finite pickup flight and count pulse focus attention on new food, with a sparkle for treasure. Use the journey clock, honor Reduce Motion/Pause, and never award anything from animation. The detail sheet explains the snack goal, chest contents, barriers/prices and optional putting shortcuts without revealing unknown routes.

## App icon

Use the official puffed-up Puff Puff pose for the app icon. `scripts/make-app-icon.swift`, compiled with `Art/PipPaths.swift`, renders the exact approved vector contours over Lagoon water. It writes `Assets.xcassets/AppIcon.appiconset` for iPhone/iPad/Mac, plus Design/AppIcon previews. iOS icons are square and opaque; macOS icons include a rounded plate with transparent outer padding. Both target configurations use AppIcon; preserve signing and bundle identity when updating it. Do not replace the official character master or regenerate his shapes.

## Custom power-up artwork

Design/Powerups/Powerups.af is the editable Affinity master for the coral heart (life), infinity heart (unlimited lives), pearl shell (hint), sea-glass lantern (lighter), coral sprig (extra taps), original luminous drop (retired Glow concept) and puff bubble (shot). Individual SVGs and native Art/ReefIcons.swift use the same paths from scripts/make-powerup-icons.py. Preserve future user edits. Use these in gameplay, inventory, rewards and Settings; ordinary navigation controls may keep SF Symbols.

## Reward tuning and completion light — October 27, 2026

Bloom grants 3 Glow on every win, plus 1 Glow for a pearl. Shots follow the November 3 rule below: every fifth newly won attempt plus a separate 10% extra-shot chance on every win. First-clear fifth-level hints remain unchanged. Treasure and golf shot rewards are unchanged.

Pearl targets are fixed content, originally legal construction taps +2, not a live shortest-solution calculation. Levels 11–12 target 4; 13–20 target 5; 30 targets 6; 40 targets 7. Reshaped levels retain targets after checking reachability. Extra taps do not change the target; using a lighter does not add a tap. Keep the optional target out of the gameplay footer.

After a first Bloom clear above level 4, or a one-time Trail food/chest/clearance reward, a stable per-save/per-event roll gives a 3% immediate boost, 5% life-only refill, or 0.5% stored boost. No rerolls through replay, reloading or save retry. The gold Trail chest guarantees the immediate type. Save format 13 stores lifeGiftSeed and optional earned reward flags; preserve legacy saved boosts, all balances and both Bloom attempts. Grants and event completion share the same atomic save/rollback.

Normal boosts retain the mint infinity heart. Only rare saved boosts use full gold, a bookmark ribbon and twinkling stars. The additional editable master is Design/Powerups/Boost-Pickups.af with matching SVGs and native paths; preserve Powerups.af. Settings debug refill grants the saved variant. Show the saved boost section only when inventory is positive.

Completed reef beds gain pearly warm/cyan illumination, three soft light ribbons and small twinkles behind the coral. Use the shared ocean clock; Reduce Motion holds the shimmer still. Earned bubbles use the finite pausable victory clock and never grant resources. Reopened wins show settled bubbles immediately. Next patch is centered; Hint includes its word and count, with + only at zero.

## Bonus putt clarity — October 28, 2026

Bonus collection requires finished + holed + 1–6 strokes + a valid best score, enforced by both UI and store. Exhausting the allowance without reaching home says Out of putts · no bonuses and allows Retry. Invalid reward-table scores give zero, and the physics entry point rejects a putt after the allowance. Previous successful scores remain history, but cannot be collected during an unfinished/failed retry. No balance or already-claimed reward changes.

BonusCourse owns the 340×570 putting layout, with tee (80,490) opposite home (260,100). A wide diagonal fairway replaces the quest maze. Chest counts never move the tee. The ball radius is 7; released fish scale is 0.62, with a brief geometric contraction from the actual charge. Keep a 60-point input target. Shore restitution is 0.86, obstacle restitution 0.78, capture radius 17 and capture speed below 270. The player still aims and chooses power; no auto-aim or random success. Optional clearances remove blockers and fin-school widens the home pocket. Baseline bank shots remain possible across each main-route clearance combination.

Save format 15 adds bonus courseRevision 2. Preserve strokes, best score, claim state, balances and all quest/Bloom progress. On migration, zero-putt rounds move to the new tee; played rounds keep their location if safe, otherwise project onto the new fairway. Holed rounds remain home. Retry starts from the opposite tee. Never reset the save to show the new course.

Bonus home uses the existing official coral cottage, a dark entrance with bright gold rim, a soft target halo, a larger coral flag and a short Home label at the exact capture position. Both target and tee stay visible without scroll-to controls. Pause and Reduce Motion hold the light steady.

## Optional quest excursions — October 28, 2026

The main three-snack/home routes remain intact. Add three two-stop optional branches: Coral garden → Ribbon cove → Tangled channel (ribbon-kelp, 4 Glow); Pearl pocket → Shell shelf → Hidden sandbank (shell-sand, 4 Glow); Fish passage → Fin lookout → Homeward current (fin-school, 5 Glow). Each follows normal discovery, backtracking, payment, lighting and saved clearance rules. New areas stay unknown on the explored map until visited. Use the existing Affinity kelp/sand/fish artwork by barrierKind.

Clearing ribbon-kelp removes the central putting kelp; shell-sand removes the upper sandbank; fin-school removes the homeward fish and expands the home water pocket. The quest still opens its existing ribbon shortcut. Golf uses its own obstacle coordinates; no requirement that its layout match the quest. Exploration widens viable aim/power choices without teleporting the tee, auto-aim or automatic success.

Save format 14 protects the new node/clearance IDs from older apps. Preserve existing food, chest and clearance sets, Bloom attempts, inventory and claimed rewards. Existing played bonus rounds keep their ball/putts; untouched rounds and Retry use the fixed tee. New branches extend layout revision 3 without relocating any old destination.


## Regional hidden finds — October 29, 2026

Each regional branch offers distinct blockers and optional supplies. The original three chests stay unchanged. Ribbon cove has Frond hollow (3 Glow to search kelp, +2 lives); Shell shelf has Buried lantern (4 Glow to uncover sand, +1 lighter); Fin lookout has Pearl hideaway (4 Glow to chase off guards, +2 hints). They are optional and do not affect the three-food/home requirement. Reuse the custom Affinity barrier/chest artwork and accent colors.

First arrival reveals a blockage. The second tap names the search/clear action and Glow price, then atomically spends Glow, opens the find and grants its loot once. Insufficient Glow cannot uncover it; replay/re-entry cannot farm it. Existing random life gifts remain once per event. Contents stay hidden until paid/opened; the rewards sheet lists only visited finds and shows Hidden find before opening. Use dynamic treasure totals (six now). New nodes start unexplored and old treasures never re-grant.

In close-up quest scenes, draw interactive obstacle/treasure/food/home art only for the current stop (plus the departure stop while swimming). Neighboring graph coordinates must not pile multiple coves’ large artwork over a paid action. The explored map still shows all known landmarks.


## Sixteen disposable design trials — October 30, 2026

Settings → Playground (DEBUG only) contains eight golf and eight path experiments, implemented in ReefLabModels.swift and ReefDesignLab.swift. Consult PLAYGROUND_GUIDE.txt for controls and the per-variant exploration advantage. These are alternatives for choosing direction, not production replacements. They must never access ReefStore, progress files, purchases, real inventories or Bloom state. Demo state is memory-only; favorites use the separate puffpuff.lab.favorites preference. The production course has since adopted the selected slingshot/current direction (see November 1 rules below); keep the experiments independent of production.

Each path has three snacks, three optional finds, a local Glow wallet and a trial Bloom refill. Repeated openings cannot award twice. Returning home transfers only the local find count into the selected golf demo. Golf offers a 0–3 finds comparison, four shots per trial, retry, one best reward set and no rewards for a miss. Changing comparison clears its best. All demos remain selectable after completion; Keep only marks a preference. Pause simulation when switching, closing or backgrounding. Preserve the official Puff Puff art even in rough layouts.


## Slingshot/current collection and illustrated searches — October 30, 2026

Playground Golf now defaults to eight SlingTrial variants (ReefSlingLab + ReefSlingLabView); the Golf collection menu preserves Original eight. Keep separate memory-only models and favorite IDs prefixed sling-. Every new variant uses a pull-back release and four trial shots. Currents differ mechanically: steering fields, relay jets, two branches, linked dial, placed jet, timed pulses, braking zone, and live dial. Finds tune each variant explicitly. The user selected slingshot with adjustable currents and authorized its production implementation on November 1; preserve the other experiments for comparison.

Path demos now use ReefSearchLab and ReefSearchLabView with official existing Affinity-derived obstacle, food, chest, cottage and coral artwork. Three regions each contain food, supply cache, coral and passage to uncover locally for 2/4/1/3 trial Glow. Search changes art and reef illumination. Eight spatial/interaction alternatives remain distinct. Three snacks allow home; optional finds transfer only a count into the selected golf collection. Sonar scans cost 1 before revealing the clearing price. Repeated clears never charge/grant again; no real resource access.

Keep playground scroll indicators visible and reset scroll position when selecting another trial. Restrict pull gestures to the generous fish input target using a named board coordinate space. Background water must remain scrollable; tap-to-send uses SpatialTapGesture. Preserve readable illustrated scenes, empty space around price labels, compact golf boards, and sidebar/scene navigation that works with both mouse and touch.


## Chosen cove and current gameplay — November 1, 2026

Production Trail uses path #1: uncover several objects in one area, find its passage to move on, or keep looking for supplies. The existing 24 area IDs, graph, six original chests, three food pickups and six clearance IDs are retained. `ReefCove` preserves four original stable object IDs per area, plus slot 4 for shot chests in eight areas. Each paid discovery saves its Glow debit, reveal, lighting and contents together; repeat taps on original discoveries never charge or grant again; shot chests are also one-time finds. Original rewards retain their stable life-gift event keys. Passage reveals at clearance areas permanently remove the corresponding golf obstacle. New side finds include five single-use current changers; opening other corals lights the local cove. Exit arrows never reveal the contents of unvisited areas. Keep Lagoon/Deep Sea, generous action-price label spacing and the explored-only map.

The six-putt production bonus round uses pull-back-and-release controls, a four-leg zigzag fairway, three directional currents just past its bends and the official fish/house. Each current gives a single strong directional impulse along the next leg and never homes automatically toward the entrance. Collectible changers are separate from permanent clearances. A confirmed change spends one; selecting the same direction or cancelling spends none. Changes survive retries, revisits and app relaunches until collection; changing a direction again costs another. Retry remains free. Reaching home in four putts or fewer is required to collect the one best reward set and unlock the next reef; five or six putts are practice only. A current qualifying finish is required, even if an earlier round had a better score. Collection is atomic and once-only, locks this section and unlocks the next (still coming soon).

Format 16 adds `currentChangers`, local `coveSearches`, and bonus `currents`; course revision 3 preserves revision-2 geometry, score and position. Revision 4 migrates the fairway and safely moves in-progress balls while preserving strokes, best score, claims, balances and custom directions. Legacy migrations pre-open already earned food/chests and accessible visited passages without awarding new supplies or removing unpaid blockers. Preserve every Bloom field, resource, claim, location and discovered area. Settings → Debug refills includes +3 changers; no debug resource buttons on the game itself. `Design/Powerups/Current-Changer.af` is the editable Affinity master; its SVG and `ReefCurrentArt.swift` share the same seven vector layers. Preserve user edits.


## Glow bulb and key — November 1, 2026

`Design/Powerups/Glow-Light-and-Key.af` is the editable Affinity master for the new round sea-glass lightbulb and matching long-stem key. The warm coral filament has no face. Matching SVGs and `Art/GlowLightArt.swift` are generated by `scripts/make-glow-light.py`; preserve later user edits. All runtime Glow icons use the bulb; paid cove markers use the key. `GlowTwinkles` moves two staggered glints among twelve rim positions on the shared ocean clock; markers use distinct seeds. No fixed center star or new repeating timer. Reduce Motion holds one quiet glint. Keep the original Powerups.af as history.


## Trail swim continuity — November 1, 2026

Start each local swim with a fresh interaction-time Date, never the render date captured by a paused TimelineView. Retarget from the currently interpolated position; obsolete completion tasks must not finish a newer swim. A free local swim holds its current point when paused or backgrounded. Saved area transitions still settle at their destination, but while visible their entry interpolation starts from the departing fish position rather than teleporting to an arbitrary edge. Confirmation must not snap the local fish if payment fails. Preserve Reduce Motion and the original fish artwork.


## Collected shots, personal chest and restart — November 1, 2026

Every valid production golf putt spends one collected shot atomically with its saved outcome. Tiny/invalid drags, zero inventory, a finished round, retry and failed saves never charge. Six putts remain the hard limit for each attempt; a failed round cannot collect bonuses. Exhausting stock earlier pauses putting without ending the attempt. Exploring to refill and returning preserves ball position, strokes and currents. Retrying resets the ball/round without refunding inventory shots or current changers.

Eight coves (start, south, lower, north, home, ribbon-cove, shell-shelf, fin-lookout) have a fifth, stable slot-4 shot chest: the area-based Glow price grants 3 shots. First reveal lights its pocket; it remains visibly open afterward and cannot grant again. Bloom provides renewable shots for retries. Existing four object IDs, original chest contents, rare Bloom milestone shots and golf reward tiers remain intact. No automatic retroactive grants. Claimed golf still locks the course.

Your treasure chest is accessible from Trail, Bloom and Pause using the existing mint Affinity chest artwork. Group explanations and balances into Bloom and Bonus golf, with Glow above both. Show active unlimited-life time separately from rare saved gold boosts. Saved boosts can be activated from the chest. Use the existing custom power-up icons and Lagoon/Deep Sea styling. Each resource's first actual grant offers a short explanation at its visible pickup. Only the current successful grant may present it; old saved pending records never launch popups on their own. Got it is saved and never repeats after acknowledgement. Format 17 adds pending/learned discovery records without altering balances, boards or golf progress. Existing saves start with empty records; inspecting the chest never grants rewards.

Settings → Restart everything is DEBUG-only and asks for confirmation. Archive exact primary/backup saves under reset-backups/<UUID> before writing a fresh reef. Refuse the reset if archival or save fails; preserve in-memory progress on failure. Clear Bloom/Trail progress, supplies and tutorial acknowledgements; retain purchase entitlements and appearance preferences. Reset the mounted Trail view and vertical tutorial preference after success. Never invoke it on a user's actual game to test a build; use an isolated fixture.


## Restart ads and interior reef gaps — November 1, 2026

Restart-sheet Watch an ad grants exactly one life and restarts the same Bloom level atomically. Resolve the old loss before granting the ad life, so it remains available for the fresh attempt. A repeated restart-ad call while lives/boost already allow play is rejected. Normal Lives & boosts Watch an ad still grants three lives and keeps the current board. Both remain free offline previews; saved attempt/checkpoint and resource rollback are required on write failure.

Levels 28–35 are all shaped now. Content revision 8 changes only 28 (Pebble lagoon, one interior gap), 31 (Crescent cove), 34 (Coral loop, an enclosed two-cell water pocket), 35 (Split lagoon, two separate interior gaps), and 43 (Diamond reef). Keep each level's tile types, generous tap limit and pearl target. Levels 37 and 40 remain squares. Started attempts/checkpoints retain their original geometry; untouched boards, fresh visits and Restart adopt the new layouts. Update BLOOM_LEVEL_GUIDE.txt for future level edits and mark each mechanic/shape's first appearance. The native checks verify all 45 solutions and optional pearls.


## Life-gift tuning — November 1, 2026

First-time eligible Bloom/Trail reward rolls are exclusive: 3% refill + immediate 15-minute unlimited lives, 5% life-only refill, 0.5% rare stored boost, 91.5% no life gift. Keep the original deterministic seed/event hash and stored bucket 100–104; never reroll completed events. The life-only refill raises lives to at least five, preserves overflow and existing boost expiry, and neither starts nor extends unlimited time. Its completion bubble and Trail banner use the custom life heart and “Life refill”, never an infinity icon or “15 min”. The guaranteed golden chest retains its fixed boost. Format 18 adds the refill reward case; upgrading preserves existing gifts, timers, supplies and progress.


## Gift chests, directional exits and completion signs — November 1, 2026

Generic hidden supplies (hints, lives, lighters, current changers and shots) use the existing mint Affinity treasure chest. Inspecting opens a centered, generously padded popup titled Open with a custom bulb and just N Glow; use the current area-based supply price (8–12 Glow). Preserve the six original barrier-backed treasure rewards/prices, food costs and passage costs. Opened one-time supply chests show their reward icon; shot chests grant three shots once at the current area-based supply price.

Place exit arrows at the screen edge matching the dominant direction between authored area positions. Up belongs at the top, down at the bottom, left/right at their sides. Spread multiple exits on the same edge and reserve the upper-left mini-map space. Keep existing graph links, passage gates, unknown labels and free backtracking unchanged.

An area is All clear only when every stable local cove object ID has been discovered. Shot chests count after their one-time opening. Derive it from saved coveSearches, without new save fields or retroactive awards. Show the small sign at the foot of that area's Trail view after its uncover animation, and matching checkboxes on both explored maps. Unknown areas stay hidden. The editable artwork master is Design/Trail/Reef-All-Clear.af, with matching transparent sign/check SVGs and native Art/ReefClearArt.swift; preserve later user edits. Ordinary passage clearance no longer uses the all-clear check symbol.


## Course pricing and contextual explanations — November 1, 2026

The original 230-Glow full-clear tuning was superseded on November 2: the 50–100 Bloom-win target applies to required snacks and home, not all optional discoveries. See Required goals and closed chests below. Existing discoveries stay paid; no retroactive balance adjustment or save reset. Prices on markers, confirmations and deductions come from the same authored objects. Bloom extends through 60; keep 61–100 as drafts.

Discovery explanations use a session-only receipt for the exact successful reward transaction. Trail explanations appear at the reveal (about 0.9 seconds for a chest), Bloom explanations as the reward appears (350 ms), and claimed golf rewards immediately. Remove the old 4.5-second global timer. Multiple explanations belong only to that one receipt. Leaving, pausing, covering the game or backgrounding cancels the presentation; reloading never schedules pending records. Debug/ad/refill actions do not trigger surprise tutorial popups. Saved learned/pending records remain compatible; an acknowledgement can resolve the current reward even if unrelated older pending records exist. Never publish a receipt for a failed save. Inventory descriptions remain available at any time.

Easy wins rotate among two in-place celebrations and four short swims. Happy hop lasts 1.1 seconds; Two little hops lasts 1.45 seconds with a smaller second bounce. Keep the body at its true header x-position, move only a little vertically, and land at the exact resting anchor with zero endpoint velocity. Deflate the official fish geometry; never swap or fade fish layers. Preserve Pause, Reduce Motion, the celebration toggle, short return swims for other styles, earned bubbles and gentle reinflation after a fully watched celebration.


The zero-hint supply panel centers the custom hint shell independently of the close control. Keep a 44-point close target with space inside the membrane (22-point side/bottom padding, 16-point top padding). The board stays visible; refilling closes the panel and does not schedule a first-pickup popup.


Buying the three-hint preview bundle during a playable non-tutorial Bloom immediately reveals the next useful coral and spends one of the three, leaving two. Save grant, refill history, consumption and revealed target atomically. Preserve moves/cells. If the same hint is already active or no useful legal move can be shown, keep all three; never double-charge a reveal. Failed saves restore the exact prior state. The existing gold glow highlights the selected coral; the supply panel closes. Ad refills retain their one-hint grant behavior.


Earned Bloom bubbles fly into geometry-anchored places beside the taps-left counter and stay there until Next/Home. One layer travels and rests with no fade-out or handoff; compact icon/count bubbles wrap on narrow screens. Reopened completed boards and Reduce Motion show them already docked. The total Glow earned now appears in its own completion bubble (November 5). Trail exploration now shows the available Glow balance beside quest progress, updating from the same saved wallet. Draw Puff Puff after obstacle/chest artwork so he stays in front; controls and confirmation panels remain usable. Shot chests visibly open during pickup, show their three-shot prize, and stay open. They are no longer tappable afterward.


## Bloom extension and cover direction — November 1, 2026

Playable limit is 60. Level 46 begins up/down + left/right combinations; 52 introduces diagonals, with only diagonal/pebble mixes at 53–54. Selected combinations resume at 55, and plain/square relief boards recur. Level 60 introduces both whole-row and whole-column coral, each a repeatable tile flipping the entire line including itself. Whole lines reach across gaps/pebbles but change only coral; lighter-held targets stay on. The authoring script leaves 1–45 and drafts 61–100 unchanged. New boards use content revision 9 and retain 34 taps, with verified 3–6-tap solutions. New orientation markers are centered; diagonal has four diagonal arrows, full-line markers have end stops on a warm badge. Reuse the current faceless coral artwork.

Unnumbered diagonal and whole-line practices use actual CoralPuzzle rules with isolated state and no resources. Store dismissal in local puffpuff.tutorial.diagonalCoral / lineCoral preferences, pause underlying gameplay and respect Reduce Motion. Save format 19 protects optional rowCorals/columnCorals and earnedLighter. Keep started or completed attempts/checkpoints exact; untouched draft boards may adopt new size/rules. Debug picker uses the shared 60-level cap. First completion of every seventh Bloom grants one lighter, with the usual bubble/docked reward, contextual receipt and bag. Existing Trail lighter sources remain; no retroactive reward or replay farming.

Protective covers are a FUTURE post-100 board mechanic, never prizes or inventory. A level supplies one permanent movable cover that must remain on a coral throughout the level. Moving uses no tap; the covered coral does not flip. Author boards that require it, validate a solution with cover movements, and let hints mark cover destinations with ×. The prior one-flip collectible was rejected because it can make boards unsolvable. Do not expose it in current levels or reward pools; consult the mechanics checklist before implementing its dedicated levels.


## Trail presentation and official treasure art — November 2, 2026

Never use “Your chest”; the inventory heading/button/accessibility name is “Your treasure.” Exploration has no footer at all, including All clear, reward text and completion strips. Keep All clear checkboxes on the maps. Essential failed-action errors use a concise alert; life gifts appear within the scene. Bonus putt is the flag button beside progress, visible only after three snacks and home and before collection. The ? explains it. Retain the actual controls inside bonus golf only.

Use First-Reef-Affinity-Export.svg from the user's current First-Reef-Art.af, imported via scripts/import-trail-art.py. Keep the exact corrected chest wood grain and band layering, inner transforms, and all ten edited assets. Do not regenerate from the old make-trail-art.py. Open chests have no decorative placeholder pearls: ReefTreasureArt presents the authored hint/life/lighter/shot/current/boost contents with a finite 1.55-second bubble burst and floating prize icons that settle above the lid. Shot chests show the actual three-shot prize and become noninteractive after opening. Reduce Motion shows the final prize pose; pausing settles to saved results. Drawing never grants loot.

Keep the current local discoveries, dark unpaid pools, map, exits and free swimming, with the earlier lush reef atmosphere: overlapping large coral gardens, cropped foreground kelp/coral, open water between planted islands, subtle caustics/plankton, and warm paid light pools. Use the established faceless vector coral and shared pausable ocean clock. Scenery never intercepts input, and Puff Puff stays in front of obstacles and prizes. Preserve Lagoon and Deep Sea.

## Required goals and closed chests — November 2, 2026

The header shows snack progress and home, not a chest completion target. Chests may contain required snacks or optional supplies; the three existing snack discoveries now use closed mint chests and retain their stable IDs, cost and eating animation. Contents appear only after a successful paid opening. Once three snacks and home are found, Bonus putt is available regardless of unopened chests or unfinished local searches. Home found before the final snack counts immediately when that snack is collected. Extra exploration stays optional until bonuses are claimed.

Unopened one-time chests remain closed; previously paid ones retain their open state. Shot chests also open once for three shots, then stay open without erasing saved lighting or completion. Inspection, cancellation, insufficient funds and save failure never reveal or grant a prize. Do not reset progress to change the artwork.

The required-path target is 50–100 Bloom wins from a fresh wallet. November 3 rebalancing: the cheapest route costs 200 Glow (50–67 wins), and the representative kelp route costs 222 (56–74). Across all 104 finds, prices range from 8 to 24, with small local finds 8–12, regular onward passages 14–22 (the first two are 10/16), snack chests 20/22/24, and clearances 20–24. Six original treasure finds cost 12–18. Optional exploration is more expensive than before: the full clear totals 1268 Glow (317–423 wins). Optional discoveries never become required gates. Preserve already-paid objects and balances without refunds, retroactive charges or save reset. The route audit checks all 606 useful passage combinations including shortcuts; markers, confirmations and deductions use the same authored cost. Tests/PathGoals.swift verifies pacing, payment and persistence.


## Introductions, one-time chests and Bloom shots — November 3, 2026

Three illustrated first-visit slides teach: find three snacks and home; win Bloom for Glow to light the path/open chests; finish tasks to play Bonus putt for rewards. Keep the official artwork, Chalkboard, short copy, readable controls and adaptive ocean background. Next/Back and swipes navigate; Finish or Skip saves hasSeenTrailIntro. Merely opening/backgrounding does not acknowledge it. The first eligible Bonus putt tap presents two slides before the course: pull back/release, one collected shot per putt, six per attempt, four or fewer to win; permanent clearances, consumable current changers, retries and one best collection to unlock. Persist hasSeenBonusIntro separately; neither intro spends resources or grants loot. Debug Restart everything resets both. Save errors keep the intro available.

Every chest is now one-time, including the eight slot-4 shot finds. Preserve coveSearches and all previously earned balances, even from old repeat purchases. Opened shot chests stay open with prize art and cannot be charged or harvested again. No ad shot refill. Every five fresh Bloom wins (replays included) grants one shot; every win independently has a 10% chance of one extra shot. Both may coincide for two shots in one bubble. Save format 20 stores bloomRewardWins and optional earnedShots (legacy earnedShot remains readable). Migrate the counter from completedBloomLevels without retroactive grants. Roll from saved seed + win ordinal and save with board completion; failed saves/reloads cannot reroll or duplicate it. Inventory explains how shots are used; reward odds and win counters stay internal.

Chest opening uses only the short prize/bubble reveal: Puff Puff holds his inspection position, with no celebration hop or duplicate approach. Keep eating/scaring/idle motion. Settings calls the fish celebration switch Bloom celebrations. Multipliers use a larger cream membrane badge with dark teal text. Trail scenery extends through the phone's bottom safe area while lower exit controls remain above it; bonus golf controls retain normal safe areas.


## Spatial Trail travel — November 3, 2026

Exit arrows rotate to the actual map bearing, including diagonals. Their position follows that bearing on the scene perimeter; deterministic placement separates labels and reserves the folded-map corner. Keep all exit targets above the bottom home indicator. Labels, visited-only map and locked onward routes retain their existing rules.

Area transitions use one fish and a scrolling world. Capture its actual local position when an exit is tapped; interpolate fish and camera in world coordinates, slide old and new scenery along the graph direction, and settle exactly at the new resting point. A shared water-shadow layer and translated paid light pools avoid rectangular seams in diagonal movement. No fish crossfade, duplicate fish, or center teleport. Reduce Motion settles immediately; Pause/backgrounding settles at the already-saved destination. Home entry still shrinks/deflates; leaving home grows back gently. No saved progress format change.

Subtle soft sand ribbons run through the local water toward hiding places and currently available exits, with slightly stronger paid light. Unknown destinations and their contents remain hidden; the route artwork never handles input or unlocks an object.


## Project location and opened treasure — November 5, 2026

The canonical project now lives at /Users/gtgchlode/code/puffpuff. The earlier outputs/puffpuff location is a symlink to that same directory, not a second version. Keep the native source, Xcode project, editable artwork and Git ignore file together here. Mac preview identity and save paths are unchanged.

Opened Trail treasure and the prizes above it remain tappable. Show a compact receipt without a heading or close button with the original authored item quantities, then an optional info control per item that reuses its existing explanation. Inspecting never grants, charges, rerolls, restarts a reveal, or acknowledges first-discovery tutorials. Eaten snack chests still explain the snack requirement. Keep receipts ephemeral and clear them on travel/pause; pause the reef while the full info sheet is open.

Treasure prizes use overlapping clusters of the official item artwork: one icon per item up to five, with no multiplier badge. The receipt always states the exact numeric count, including quantities above five. Keep clusters and brief opening bubbles compatible with Reduce Motion and maps; no Bloom celebration at a chest.


Bloom completion now always includes a Glow bubble: +3 normally, or +4 total when the pearl target is met. Combine base and pearl Glow so the bonus is not counted twice visually. Reuse the existing rise-and-dock animation beside taps left, with the Glow bulb and exact +3/+4 count. Keep reward crediting unchanged and drawing read-only; existing pause, celebration-disabled and Reduce Motion behavior still applies.


## Hint drops and debug replays — November 5, 2026

Every newly completed Bloom attempt, including a replay, has an independent 8% chance of one extra hint. Meeting the pearl target adds a separate 5% chance of two extra hints. Keep the first-clear every-fifth-level hint; all grants stack (up to four total). Roll from the saved lifeGiftSeed and next bloomRewardWins ordinal with separate salts from each other and the shot roll. Save the exact earnedHints count, inventory increment and completed board atomically; failed saves roll back, reopening a win never grants or rerolls. Format 21 retains all older state and the legacy earnedHint boolean, with no retroactive grants. Completion shows one hint bubble with the exact total; descriptions explain usage, never reward odds.

Only the explicit debug level picker passes replayCompleted:true. A completed selection, including the current board or a completed checkpoint, becomes a fresh playable replay while preserving the original checkpoint. Unfinished same-level selections and normal Trail-to-Bloom navigation still resume exactly. Completed replays cost no life to start; ordinary abandonment/loss rules and save rollback remain unchanged.


Last-life restart: eligibility is checked before the old attempt's loss. A normal restart at one life debits to zero but still starts its funded new attempt. Persist attemptStarted so it stays playable across relaunch. At zero, another normal restart is rejected; the one-life restart ad remains available. There is no free extra life and no refund on a win. The restart sequence is 5→4→3→2→1→0; save failure restores the prior board and balance. The unlimited-life heart already contains infinity: do not add a second ∞ text glyph beside it; retain the countdown and accessibility label.

When the inline Hint supply panel opens, scroll its own bottom anchor into view after insertion/layout. Do not scroll to the board's top, which leaves the controls below the viewport. Keep the board in the same ScrollView, and skip the scrolling animation with Reduce Motion.


## Trail polish, extra currents and hole-save fix — November 5, 2026

Compact paid-action popups retain only the centered action title and N Glow button; opened receipts have no Found heading or X. Tapping outside dismisses without triggering an underlying purchase, exit or map; open-water taps can still send Puff Puff swimming. Receipt info stays available. Keep actual useful gameplay rules in item descriptions; odds, hidden reward schedules and replay/win counters are internal only.

After a snack is eaten, draw the official food stem/leaves above its open chest. Enemy schools use the edited vulture-fish layers, animated with the shared 48-second ocean clock and PuffPuff fin/tail/blink choreography. Fish keep a fixed loose-school formation while paddling in place, then dart outward on a scare; do not use circular motion. Shared ocean time pauses; Reduce Motion holds still. Preserve the Affinity masters and importer metadata.

Sand/kelp coral and passage clearances now grant one authored surprise supply (shot, hint, life, lighter or current adder), recorded by stable object ID in firstReef.clearingRewards with the Glow debit. Only new paid finds award it; old discoveries never receive retroactive supplies. Show the actual prize with brief bubbles and a read-only receipt. No Bloom celebration. Original chest/snack rewards and required-path prices remain intact.

Local sand paths extend through their arrows to shared world-space seams; opposing halves meet throughout camera travel. Keep existing routes, gating and bearings. The little chart starts upper-left, can be dragged/flicked anywhere inside the scene's safe bounds, keeps its position while changing coves, and is not stored in the save. Tap still expands it.

Current adders are separate from current changers. A player can earn one through a new Bloom-win roll (internal tuning: independent 5% from saved seed/win ordinal) or an authored sand/kelp find. Save earnedCurrentAdder, the inventory and win together; use the existing reward bubble, first-discovery receipt and Your treasure under Bonus golf. A current adder uses the existing Affinity swirl with a coral plus, with portable Current-Adder.svg. Settings debug supplies includes +3.

Before a putt, Add current lets the player pick open water, choose one of eight directions and explicitly spend one adder. Invalid placements, cancellation and save failure spend nothing. Keep added currents away from home, barriers and other currents. Each gives the same one-push-per-shot physics as existing currents. Added currents persist during the round, exploration and relaunch; Retry clears them without a refund. Permanent clearances and existing current-changer directions persist. Save format 22 retains older saves and adds these optional per-round/per-clearance fields with zero initial adder inventory.

Bonus physics, final position, rendering, validation and collection must all use BonusCourse.home (260,80), not FirstReef.home (the quest location at 260,100). The old mismatch made winning putts fail validation and roll back. Regression tests cover saving/reopening finishes in 1–6 putts, one-time qualifying collection and reachable hole-in-one bank shots.


## Trail mini challenges and free debug replays — November 5, 2026

Unpaid, non-chest kelp and enemy obstacles offer Play or a 4× base-Glow bypass. Generic closed supplies and snack chests retain their prices; sand is unchanged. This explicitly supersedes the old cash-only route target: winning challenges is the alternative to the expensive bypass. Existing paid finds never become locked again. Kelp uses one introductory bent course, four moves, and touching the kelp ends the attempt without bouncing. Enemy bowling uses two fish, four moves, and a coral prison goal. Each valid real move consumes one collected shot; entering, inspecting, retrying and invalid drags are free. Retry never refunds spent shots. A win grants the same one-time clearance/supplies as payment, with no Glow debit.

Save format 23 adds optional miniChallenges keyed by stable cove-object ID. Save the final simulation and shot debit before playback; a winning clearance/reward is part of that same transaction. Failure rolls everything back. Exit/background settles at that saved result; leaving and returning resumes the attempt. No retroactive rewards or migrations that reset progress. New prison vector master: Design/Trail/Reef-Prison.af and matching SVG; native drawing is ReefMiniArt. Reuse the official fish and kelp.

DEBUG Settings → Replay kelp opens the same course in free, memory-only practice. It can be retried indefinitely, even after a real clearance; never access ReefStore, inventory, purchases or persistence from the practice view. Settings → Playground → Enemy challenges offers Timed school (both moving fish in one shot), Fish bowling (four shots), and Shell setup (move two shell bumpers before shooting; bank off a shell and sink both fish in three shots). All are free, isolated trials. Shells lock after the first shot, and Retry unlocks their placement. Preserve scrolling outside the fish/shell hit targets.


Trail transition snapshots call drawing helpers on an unmounted ReefCoveView. Those helpers must not read @Environment: resolve pause/interaction in the installed scene and pass it explicitly. In particular, foreground(..., interactive:) receives false for the departing cove. Keep collected treasure inspectable even when new actions are disabled; do not replace its inspection eligibility with the spending gate. An isolated moving/paused transition with opened treasure reproduced ten SwiftUI Environment<Bool> warnings before this fix and zero after it.

## Chest clarity, fish motion and challenge replay — November 5, 2026

This supersedes the opened-treasure receipt instructions above: opened treasure has no tappable receipt, contents popup or permanent prize cluster. Keep a brief prize/bubble reveal, food stems and actual atomic reward grants. Suppress automatic item-explanation sheets for chest openings; item descriptions remain available in Your treasure. Closed supply chests show the Glow key and cost in front of the closed official artwork with a warm halo. Never charge on inspection.

Enemy fish use Rossark-style pivoted tail/fin motion, breathing, blinks and small independent drifting arcs from the shared ocean clock, not zero-width flips around a circle. Preserve exact Affinity source layers and importer wrapper. Use the same rig in mini challenges and other school drawings. Pause freezes all decoration and Reduce Motion is still.

Remove Replay kelp from Settings. During DEBUG, cleared kelp/enemy locations offer Replay directly on the Trail. Replays use the matching isolated practice arena, with free moves, no reward grants and no gameplay-save changes; release builds have no replay controls. Retry/Continue stays outside the challenge ScrollView, pinned below it, including all playground variants. The prior unmounted-view environment safeguard remains in force.


## Individual easy encounters and goal entry — November 5, 2026
All 25 existing kelp obstacles now have individual gentle bends, solvable with three straightforward shots. The 32 existing enemy spots mix 11 moving-school timing challenges (one shot) and 21 multiple-shot challenges (four-shot limit, tested two/three-shot solutions). Layout IDs derive deterministically from the stable area/slot list; save each attempt's optional layout and timedEnemies fields. Older attempts with missing fields retain their original layout and four-shot rule until retry. Current clears/rewards stay one-time. Do not add new trail sections or make these harder. Shell setup stays in the playground for a later trail.

Use Scare enemies as the title. Say hole in instructions, never prison or Fish bowling, and omit the each-move-uses-one-collected-shot line. The existing drag/release control and shot spending remain. The new editable goal is Design/Trail/Reef-Goal-v2.af with matching SVG/native paths. Goal walls share endpoints with physics; entry requires reaching the recessed opening at a capturable speed. Interpolate the final 0.55-second entry and size reduction; never teleport a fish to its seat. Hard shots can bounce out.

Kelp barriers draw visibly around their Glow key, above the water shadow. Paying or winning parts the original grouped fronds in 0.65 seconds, leaving them spread around the opening on later visits. Animation finishes before a first-time supply explanation. The game board sizes to the available challenge viewport; Retry/Continue is always outside its scrolling content.


## App naming — November 5, 2026
The App Store listing title is PuffPuff: Glow Puzzle (19 characters), superseding the earlier Golf & Glow title. Keep the Home Screen name exactly puffpuff, lowercase with no spaces, through CFBundleDisplayName. App Store naming is separate from the Xcode project, scheme and bundle identifier; do not rename those or change save identity for the listing title.


## Shared golf aids and timed-school continuity — November 5, 2026

The arena supplies its visible patrol phase to the shot solver. Never read the outer sheet's ocean clock for launch: it can be paused or have a different epoch. Retry retains arena identity and interpolates the existing fish to a moving patrol destination over 0.65 seconds; the school clock continues, with no teleport, fade or repeating view reset. Reduce Motion and backgrounding settle immediately. Pinned Retry/Continue remains visible.

Current adders and bouncy blocks work in final bonus golf and every kelp/enemy mini challenge, including the three isolated enemy playgrounds. Inspect/place/cancel is free; explicit Use consumes one atomically. They stay for the current attempt, including relaunch or leaving and returning; Retry removes the placed items without refund. Real shots still consume shot tokens. Keep fixed currents with changer controls on the existing final course; turnable currents in later mini-challenge trails are backlog, not part of Trail One.

Bouncy blocks reflect Puff Puff and struck enemies; added currents give each moving body one directional push per current per shot. Reject unsafe/overlapping placement, preserve the hole, and keep blocks out of the timed school's patrol. Placement and drawing must use the same geometry. Power-up art is the faceless coral cushion in Design/Powerups/Bouncy-Block.af and matching SVG/native ReefCurrentArt. Preserve later user edits.

User-approved acquisition: independent 5% bouncy-block chance on each fresh Bloom win (replays included), plus four one-time optional sand/kelp finds at south:2, food-garden:3, ribbon-cove:0, shell-shelf:2. Existing finds never re-grant; keep prior reward assignments elsewhere. Save format 24 adds zero-default block inventory, earnedBouncyBlock, and optional placed currents/blocks on mini attempts and blocks on bonus attempts. Old progress/resources remain unchanged. Show actual rewards in Bloom bubbles, explain in Your treasure under Golf, and provide +3 blocks in DEBUG supplies only. Playground supplies are free and memory-only.


## Inspect earned Bloom prizes — November 6, 2026

All earned Bloom bubbles are tappable during their flight and after docking. Show the official item icon, the earned quantity/title and a short usage explanation in a centered membrane. No drop percentages, reward schedules or earning instructions, including accessibility copy. Tap outside to dismiss; no X or extra action required. Pause the celebration while inspecting and resume from its existing clock. Keep the board visible, fit narrow screens and scroll long text at large type sizes. Inspection is local presentation only: never grant, spend, reroll or acknowledge a discovery. Preserve settled rewards on reopened wins and Reduce Motion, and keep Next/Home and other controls usable outside the bubble hit areas.

More-taps and zero-hint panels reserve their own temporary space through Bloom's bottom safe-area inset. Keep their full controls above the home indicator, with the board visible and scrollable above. Limit the tray to half the available viewport; unusually large text can scroll within the tray. Closing/refilling removes the inset without jumping the board to its top. Keep scroll indicators visible. Do not restore the old scroll-to-board-top behavior or rely on scroll-to calls across the animation container to reveal essential controls.

After a Bloom win, keep the remaining-taps badge but mute it to grey. It becomes a read-only button showing the exact puzzle.moves count. Only a won pearl/tap bonus adds shared-clock gold sparkles and +1 Glow in that summary. The Glow prize bubble still includes that same bonus in its +4 total; inspection must never grant it again. The popup has no target, odds or earning instructions, and dismisses on an outside tap.

Bloom’s header shows only the custom heart (or active infinity heart), with no persistent life count/refill timer. Tapping opens a small anchored balance/timer peek for 10 seconds. Outside taps dismiss it without reaching the board; timeout, leaving, backgrounding or changing level dismisses it too. Cancel its one-shot task on dismissal. Keep the full Lives & boosts sheet available through its other existing entry points; preserve refill timers, lives, ads and saved boosts.


## Free Bloom replay and Watch your moves — November 6, 2026
A completed board offers Replay until Next advances. Replay is a memory-only attempt with free restart/hints, no inventory use, no rewards or life loss, and no campaign/save changes. Preserve the original completed board until advancing; normal end-of-cap actions must not start the campaign over. DEBUG level selection remains separate. Watch your moves is read-only sped-up playback of actual taps and lighter placements, with pearl light trails and a golden finish. Save optional recording metadata atomically in format 25; old mid-attempt boards cannot reconstruct missing taps. Record new attempts only, and include repeated/mistaken taps in their real order. Playback never solves a board or mutates progress, pauses with backgrounding, and offers manual steps with Reduce Motion. Both sheets keep Done/Restart/Next controls outside scrolling content.


## Approved Bloom mix through 70 — November 6, 2026
Historical November 6 approval through 70; DEBUG level picker uses the shared cap. The later 71–100 approval below supersedes the draft cap. User approved the exact 60–70 mix in BLOOM_LEVEL_GUIDE.txt. Preserve level 60 as its whole-row/whole-column introduction. Levels 63 and 67 are the only no-whole-line boards in this range; 63 has two diagonals/two pebbles, 67 two diagonals/no pebbles. Other levels vary row/column, up/down, left/right, diagonal and pebbles, across square and shaped footprints. New boards have content revision 10 and 38 taps; all shortest solutions use their selected special rules and take 4–7 taps. 70 keeps pearl target 9. Preserve played/completed/checkpoint attempts; only untouched drafts or fresh starts adopt the new pack. Do not add protective covers before 185.


## First-trail difficulty and Bloom playback polish — November 6, 2026
Multi-shot enemy encounters now allow six shots; kelp remains four and timed schools remain one. A collected shot is still spent per real launch. Format 26 adds optional shotAllowance, preserving legacy decoding. Unfinished old four-shot enemy attempts gain two tries, with positions/captured fish/tokens unchanged; previously won clearances stay won. Never reject or reset old saves for the new cap.
Enemy holes capture once the fish passes into the opening regardless of speed; preserve entrance-wall collisions and the smooth half-second arrival. Bonus home also captures at any speed. Captured fish never bounce out. Shot strength now makes the official fish visibly swell in both shape and size, then smoothly shrink after release; movement/collision sizes and launch physics stay unchanged. Replay and Watch your moves use separate full-width rows to avoid truncation. Playback is about 50% slower, with a longer initial/final hold.


## Eight shots and tap refunds — November 6, 2026
User selected EIGHT shots for first-trail multi-shot enemies, superseding the provisional six. Preserve kelp four and timed-school one. Upgrade unfinished four/six-shot enemy attempts to eight without resetting positions, captured fish or spent tokens.
Bloom: immediately tapping the same coral again reverses that paid tap, restores its board state, and returns one tap to the allowance. The reversal itself costs no tap; two recorded clicks net zero counted taps. Then that reversal pair closes, so a third tap spends one again. A different coral starts a new reversible tap; a successful lighter clears reversal eligibility. Hints and inspection do not change the board. Both real and practice games use this rule. At zero taps, only the immediately reversible coral remains tappable. A reversal refunds taps only, never a heart; preserve existing once-per-attempt loss handling. After level 5, show the undo explanation once on the first refundable reversal. Show it again only after six consecutive taps on the same coral during a level. Keep mini-board behavior out of that reminder; after mini-board play is introduced, a separate one-time popup explains that a mini-board advance cannot be undone.
Keep puzzle.moves as the full physical tap count and recording as all actual actions in order. Optional countedMoves/undoTap in format 26 preserve the allowance and eligibility across relaunch/checkpoints; legacy attempts retain their existing counts without invented refunds. Tap refills use counted taps. Progression uses the board and counted allowance, so a large recorded total cannot block an otherwise valid win. Pearl efficiency and bestBloomMoves retain the actual-tap score. Save lastBloomTapTotals (total/count) per successful campaign level for future Pro statistics, with no new Pro purchase/UI or retrospective invented counts. Free practice never writes statistics, rewards or lives.


## Approved Bloom through 100 and centered current adders — November 6, 2026
Historical approval through 100; superseded by the current 101–185 extension below. The 71–100 content, mechanics and saved attempts remain preserved.
Burst coral flips itself and all eight adjacent coral, clipping at edges and skipping water, pebbles and held-on lighters. It is reversible like other coral and respects tap refunds, native hints, free practice and recorded playback. Optional burstCorals is saved in format 27; older saves decode with none. Save validation rejects overlapping/out-of-bounds rule positions. 85–87 introduce one, one and two bursts without other special types; 88 adds pebbles; 89 is a plain breather; 90 adds a whole row. Bursts recur at 92,95,98,100, not on every later board. The free unnumbered practice appears before first seeing a burst and is remembered with puffpuff.tutorial.burstCoral; Debug reset clears it.
The faceless rounded anemone master is Design/Corals/Burst-Coral.af, with matching SVG and native CoralPaths. Ordinary coral still uses its original three species. Burst uses a centered eight-ray sunburst glyph and existing shared-clock rooted movement/Reduce Motion. Level 100 uses the bubble-spin finish.
Current adders retain their existing swirl and coral badge; move the badge/plus to the center (50,50). Design/Powerups/Current-Adder.af, matching SVG and ReefCurrentArt share the placement. Do not change the current changer or power-up behavior.


Watch your moves speed — November 6, 2026
A pinned Slow–Fast slider interpolates between the relaxed 220–380ms move intervals (650/1400ms holds) and original 100–240ms intervals (450/1100ms holds), using the existing action-count formulas. Default is the midpoint. Remember locally with puffpuff.bloomPlaybackSpeed; it is a viewing preference, not saved gameplay. Changing speed preserves the exact current action/ripple, including while paused; never restart, skip or reroll. Again uses the selected speed. Pause/backgrounding freeze playback and cancel/reschedule finite completion work. Reduce Motion retains manual Next tap and omits the inactive speed slider. Keep controls outside the board ScrollView and preserve the no-store/no-rewards viewing boundary.


## Future Teller — November 6, 2026
A rare separate Bloom consumable unlocks after completing level 50 (a previously completed later level also qualifies). Its glimpse is a read-only target arrangement drawn over the actual board, with the surrounding game hazy and only the final coral highlighted. Use an inline overlay, never a sheet/modal; scroll the live board into view and preserve its position where space permits. Never show the full remaining tap sequence or mutate the live board. The player works out how to reach the target. Use sparse copy: Aim for this; Then tap the gold ring. Keep playing stays pinned beneath scrolling content.
One use saves futureTellerFinalTap and the inventory debit atomically; reopening the same attempt's glimpse is free, including after relaunch. Ordinary taps do not change the target. Derive its cells from the solved board with that single pulse reversed, respecting shapes, pebbles and all special tiles. Lighters update the preview's protected cells; if they eliminate every target of the final tap, choose a new valid final pulse at no cost. Winning or Restart clears it. No taps, lives, recording entries, rewards or live-cell changes from inspecting. If no solution fits the remaining allowance, keep the item. Free practice clears the glimpse/reward fields and spends no inventory.
Initial internal tuning is an independent deterministic 2% roll per fresh Bloom win once unlocked; no retroactive gifts or rerolls. Save the exact earnedFutureTeller flag with the win; display its floating/docked reward bubble and first-pickup explanation. Inventory places Future Teller in Bloom. Debug refills offers +3; no new ad/purchase route. Product descriptions explain use only, never probabilities. Format 28 adds zero-default futureTellers and optional attempt/reward fields, preserving all prior progress/resources/checkpoints.
The new faceless crystal-reef icon has matching Design/Powerups/Future-Teller.af, SVG and native ReefIcons layers. Preserve later user edits.

Future Teller presentation: its use/reopen control sits below the Hint/Restart row. Tapping outside the glimpse or Keep playing dismisses the haze. Underlying game controls are inactive and hidden from accessibility during viewing; the preview never accepts gameplay taps. Backgrounding/exit closes the presentation without discarding the paid glimpse. Keep controls visible on narrow/short screens and honor Reduce Motion.


Hint controls — November 6, 2026
Gameplay Hint and Future Teller controls show their custom icons and counts, with accessible names instead of repeated visible names. A saved glimpse has a soft warm glow, breathing with the shared ocean clock and steady under Reduce Motion. It stays below Hint and reopens immediately for free. Before spending a Hint or Future Teller, show a concise Use confirmation; cancel/outside tap spends nothing. Settings “Confirm hints & Future Teller” persists locally as puffpuff.confirmHintUse and defaults on. Free tutorial guidance, reopening a glimpse, and zero-inventory refill flows skip this confirmation; buying a hint bundle still reveals its included hint in the existing transaction. Pause underlying input/animations while confirming, clear pending confirmation on background/exit/level change, and keep inventory debits inside the existing atomic store methods.


## TestFlight tools and navigation — November 6, 2026
Testing tools are available in local Debug/simulator builds and verified StoreKit sandbox/Xcode app environments, including TestFlight. Release includes their code but hides all entry points until AppTransaction.shared verifies the bundle and sandbox environment. Production, unverified, unavailable or failed checks leave them off. Never persist this permission, infer it from a save/UserDefaults/receipt filename, enable DEBUG in Release, or change signing identities. Check on foreground and Settings; no purchase, account sync or sign-in prompt. Gate refills, reset and debug level replay in the store as well as UI. Playground and cleared kelp/enemy practice replays use the same runtime permission. Reset keeps its confirmation and backup. Existing gameplay/save schema is unchanged.
If a Trail reveal or paid route costs more Lumes than the player has, show the exact cost and balance first, with Go to Glow and Not now actions. Only Go to Glow resumes the current puzzle; dismissing the prompt keeps the player on the Trail and changes nothing. Never spend resources, clear the obstacle, abandon the board, or navigate before the choice and successful save.
Bloom has a compact folded-map button in the upper-right corner, above Pause. It returns to the exact Trail location through the normal save-preserving Home action. The header treasure button remains. Trail and bonus introductions use finger-following horizontal paging, vertical scrolling within long slides, and equal Back/Next buttons. Back is disabled on the first slide; swiping at the last slide cannot finish/acknowledge the intro. Only Skip/final action acknowledges it. Honor Reduce Motion and keep controls on screen.


## Approved Bloom through 185 — revised November 10, 2026
Levels 1–100 and their saved attempts remain unchanged. Levels 101–185 are authored in BLOOM_LEVEL_GUIDE.txt and Resources/BloomLevels.json. The extension introduces linked pairs at 105, caged coral at 125 and the coupled mini-board at 150. From 161–185, linked groups contain at most three coral; most boards use one pair or trio and some use two separate pairs. Level 170 introduces the trio. These levels mix existing special tiles with linked coral, except link-free palate cleansers 165 (burst, two pebbles) and 180 (whole-row, up/down). Level 185 has a trio and a separate pair. Linked groups keep their same-color center chain marks and have no connector lines; each member flips once without a second ripple. Caged coral cannot be tapped directly, but any ripple that reaches it flips it; it counts toward the all-lit goal. The mini-board starts with an alternating on/off pattern; its four ordered color patterns leave every mini light on. Wrong-order colors still affect the main Glow board but do not advance the mini sequence; both boards must be all lit to win. Preserve levels 1–160 and all started attempts; only untouched revised boards adopt new authored data. Content revision 15 migrates untouched levels 161–185; saved attempts retain their current boards until Restart. The DEBUG picker, progression cap, save validation and progress display use 185. Budgets are 42 through 149, 34 for 150–154 and 42 for 155–185.

## Century Reef special level — November 9, 2026
Level 100 is the 6×6 Century Reef, marked SPECIAL LEVEL in Bloom and preserved as a milestone. It uses existing row, column, up/down, left/right, diagonal, burst and pebble mechanics. The bonus reward types/payouts are not yet decided; do not invent or grant them. Save validation permits size 6 for this board. Keep existing started attempts intact; untouched level 100 and fresh replays use the oversized content.

## Movable cover artwork approved — November 12, 2026
The user approved Design/Powerups/Movable-Cover.svg: clear sea-glass dome, shell
handle and gold rim. Movable-Cover-Approved-Sheet.svg/.png records its appearance
over lit/unlit coral and at board scale. Preserve Protective-Cover.svg and all
earlier artwork. The cover is a board-supplied, permanent, freely movable piece
that blocks changes to its current coral; it is not a consumable or reward.
Introduce it at 201, superseding the earlier after-185 timing. Levels 186–200
use existing mechanics only. The extension plan has exactly 16 mini-board levels
within 201–250: 207, 210, 213, 216, 217, 218, 220, 226, 229, 232, 236, 237, 238,
240, 244 and 247. Level 250 is approved as a 6×6 milestone; extra bonuses remain
undecided. The extension is implemented as described below.

## Glow through 250 — November 13, 2026
Levels 186–250 are authored in Resources/BloomLevels.json. All original 1–185
entries remain unchanged. The full approved mix and exact shortest tap counts
are in BLOOM_LEVEL_GUIDE.txt and GLOW_LEVELS_186-250.txt; one verified minimum-tap
route per new board is in Tests/Glow186-250Solutions.json. Preserve these mixes,
including the 16 mini-board levels listed above. 200 and 250 are marked 6×6
milestones; no extra milestone bonuses are granted while those remain undecided.
Allowances are 42 through 199, 40 at 200–209, 38 at 210–219, 36 at 220–229,
34 at 230–239, 32 at 240–249 and 30 at 250. Do not lower existing started boards.
Cover levels are 201–205, 221–223, 225, 241, 243 and 246. The first two teach it
in 3 and 4 taps; later cover reefs use shaped footprints with at most 16 coral.
The permanent cover always occupies a coral, blocks every flip to that coral,
and moves for free through Move cover then a destination tap. Tapping its coral
normally still sends that coral's ripple. It cannot be removed or consumed.
A covered sleepy coral cannot receive a lighter. Moving the cover ends the
previous tap's undo eligibility; it does not unlock a second immediate Restart.
At zero taps, both undo and cover movement are blocked. Restore cover state on
restart, relaunch, checkpoints and free replay. A paid hint first marks a cover
destination with × and then reveals the tap, without a second hint charge.
Future Teller includes the ending's cover position. Playback records free cover
moves without counting them as coral taps. Save format 33 protects these rules;
older boards, balances, Trail state and completion history migrate unchanged.
The exact cover solver uses exhaustive BFS on bounded authored footprints and
counts coral taps only. Cover/mini-board combinations are not authored here.
Run scripts/check-glow-extension.sh along with the existing layout, playback,
lives, Future Teller, testing-access and Glow-path regression checks.


## House floor, ceiling and room artwork — November 19, 2026
Floor furniture must keep its entire contact footprint inside the curved sand
floor, including during drags and at every zoom. ReefHomeGeometry follows the
Affinity floor contour; bed/lamp bases, planter root and rug have distinct
footprints. Chandelier placement follows the ceiling and its cord changes
length; interaction swings the cord and pendant from the fixed ceiling anchor.
Keep legacy saved room coordinates readable; clamp their displayed positions
without resetting progress, ownership or resources. New moves use floor bounds
and visible-item collision checks. Save format remains unchanged.
House navigation keeps zoom/pan; do not restore the four area shortcut icons.
Sand details and reef-window scenery are clipped inside their outlines.
Design/CoralHome/Sand-Reef-Room contains the new editable Affinity master and
matching SVG/native preview. Preserve the previous Modular-Room artwork.
Moonlit-Pearl/Linework-v3 contains the latest furniture art and redesigned
fountain; this collection is still design-only. Preserve older masters.
Check scripts/check-glow-path.sh and scripts/check-house-rest.sh for room
placement, legacy saves, move/store/reload, rollback and rest behavior.


## Concealed cottage room — November 19, 2026
Remove the decorative ceiling ribs and empty alcove/sill from the house.
The right wall now has a partly collapsed plaster section and rubble pile
concealing a future room. The user chose discovery after a later world,
not after Bailey; the exact world/condition is undecided. Keep it closed
and noninteractive until that progression is designed. Do not invent
an unlock level, payment, or reward. RescueArt.hiddenRoomWall is separate
from the fixed architecture to support its eventual reveal.
Confirmed direction and bounds: the passage is IN THE RIGHT SIDE WALL,
with rubble spilling LEFT into the existing room and the future room
continuing right. Keep ALL artwork INSIDE THE COTTAGE EXTERIOR OUTLINE.
It crosses the inner side-wall boundary, not the cottage silhouette.
Do not make a front-facing hole or an alcove. The cavity and rubble use
the exterior clip, with the cottage perimeter drawn above them.
Floor furniture constraints remain unchanged.
Latest editable master: Design/CoralHome/Sand-Reef-Room/Hidden-Room-Wall/
Grounded-Rubble/Coral-Cottage-Grounded-Rubble.af, with matching SVG
and native preview. November 21 cleanup: no broad platform-like shadow or
protruding passage-floor polygon. The recess ends behind the rear stones;
small pale contact shadows ground the rubble on sand. Keep the lower
side-wall rim continuous beneath the rubble.
Preserve earlier room masters. Floor constraints and saves are unchanged.
