# Private NX2navi renderer update, November 11

`games-action/nx2navi-local-bin-0.7.1_p20261111` carries runtime source
`587d006` and packaging source `8ae568c` from the private local NX2navi
checkout. The runtime uses the verified earlier generated guest objects, with
`-O2 -march=znver2 -mtune=znver2`; builds inherit Portage MAKEOPTS unchanged.
The existing private RomFS distfile and PlayStation prompts are retained.

The Linux repair records converted geometry commands in order and counts
occlusion only around the actual draw. A skipped pipeline leaves its proxy's
visibility unknown rather than permanently hiding it. A private Kokiri Forest
check rendered Link, Navi, Mido and ground for eight world seconds: 2749
presents, zero Vulkan validation errors, shader failures or skipped draws.
The sword-chest ground defect has not been reproduced at its exact location.
Heavy unrelated host workloads prevented representative performance results.

`games-util/nx2navi-android-0.7.1_p20261111-r1` supplies APK version 5 as a
PC-owned development candidate. Actual phone checks establish correctly
composed landscape presentation and a visible title background. Eager/shared
and deferred GPU pool tests, 64 native compressed-texture checks and partial
clears at half/quarter shadow scale pass on both devices. Real phone/PC save
exchange over the tailnet also passed in both directions with isolated saves.
A full Android scene remains unverified: the latest scene load was killed
with LOW_MEMORY. The APK embeds a version-checked 768 MiB texture-heap overlay
for further testing, not a claim of complete phone playability. It omits the
diagnostic Vulkan validation library. A Portage update only changes the PC
payload; it does not contact, install on or launch a phone.

These packages are optional. No desktop delivery catalog or profile package
set changes. Earlier recipes and immutable archives are preserved. No model
worker or external review was started.

## Controller font follow-up

Linux revision 1 overlays the immutable base kit with
`nx2navi-prompt-fix-20261111.tar.zst`, generated from prompt-tool source
`27f133e` with packaging `ee3c7ce`. Transparent monochrome artwork keeps the
letters inside outlined buttons; filled artwork retains its negative lettering.
Three regression groups cover Xbox face letters, PlayStation shoulder labels
and filled-button lettering. The actual phone now shows the Xbox B label.
The compiled Linux runtime and game image are unchanged by this revision.
