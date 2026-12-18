# QCWv5 — reorganised engineering working tree

Migration date: 2026-12-18. Source: QCWv4.tar.gz. This is a directory reorganisation, not a new circuit or mechanical design revision. Keep the original archive separately as the immutable recovery copy.

## Where to start

Open the original-named `.kicad_pro` in the relevant project directory:

| Directory | Design |
|---|---|
| projects/QCW | Main QCW electronics |
| projects/Arm | Arm assembly and board |
| projects/Disk | Disk schematic and main board |
| projects/Disk_with_middle | Separate alternate disk board and matching project settings |
| projects/Baffle | Baffle mechanical PCB |
| projects/Strut | Strut mechanical PCB |
| projects/NEMA34_mounting_plate | Motor mounting plate, PCB, generator scripts and manufacturing DXF |
| archive/Empty_drive_plate | Original empty wrapper; retained to avoid data loss, not an active board |

Historical manufacturing ZIPs (Gerbers, drill, BOM, placement, etc.) are retained under each project's manufacturing directory. They are historical exports, **not regenerated or approved for fabrication**. The alternative disk board still uses its original unusual base filename to avoid changing project identity. The NEMA34 generators are in its generators subdirectory; run them from the project directory if you want default output paths to be in the project root.

## Mechanical design families

- mechanical/LICC — latest three-diameter source, SVG inputs, historical iterations and release archive. The recent file is LICC_body_M6_V1_2_three_profiles.scad.
- mechanical/Fan_manifold — Fan_Manifold_V2_8.scad and STL.
- mechanical/Flanges — flange development; the Arm-origin variants are segregated.
- mechanical/Shaft_coupler — coupling and drive-related designs (NEMA34 family in its own subdirectory).
- mechanical/Bobbins, Magnetics, Rod, Claw, Mechanisms, Resistor_rework — model families.
- experiments — geometry and unclassified experiments kept for review.

Co-located SCAD inputs and source versions remain together. The flange_ribs_89_more_air.scad source is newer than its STL; do not assume the STL is the latest geometry. No generated meshes were rebuilt.

## Libraries and dependencies

- libraries/footprints: distinct original footprint namespaces. Same-name but nonidentical footprints are intentionally retained. Project fp-lib-table files preserve the existing aliases Library, QCW3, qcw, Gaps, baseboard and Fan, with separate physical directories where those aliases had different meanings. The alternate disk's Library alias points at the original Arm fan footprint namespace.
- libraries/symbols: QCW and Arm symbol libraries. Arm has a new sym-lib-table registration for BK-82, which was present but not registered in the archive.
- libraries/3dmodels: shared component models. Assembly STEP files and some model families remain with their corresponding design source. The referenced paths have been rewritten; each project lives two levels below the repository root, and model paths use the consuming project's KIPRJMOD.
- Standard KiCad 8 libraries (symbols and footprints) and its 3D model path KICAD8_3DMODEL_DIR. The original KiCad 8 design format and environment variable are retained; configure the legacy variable if opening in a newer installation.
- OpenSCAD with BOSL2 installed separately in the OpenSCAD library search path (34 sources depend on it). No arbitrary library revision was bundled.
- FreeCAD for editable FCStd models; Python 3 and ezdxf for the mounting plate DXF generator.

## Known unresolved items (pre-existing)

1. Unused custom footprint Transformer_Coilcraft_CST1 references missing libraries/3dmodels/QCW/Coilcraft-CST1.step. None of the current boards uses it. No substitute model was created.
2. The Arm schematic contains the unqualified footprint fields `3115FS-23W-B30-A00` and `Fan`. The existing board has embedded footprints. Review assignments before schematic-to-PCB update.
3. Arm and Disk schematic references `Capacitor_THT:C_Disc_16.0mm_W5.0mm_P10.00mm` were not found in the installed KiCad 10 standard library. No footprint assignment was changed automatically; check against the original KiCad 8 library and select a verified footprint if necessary.
4. Native 3D visualization, ERC/DRC, physical manufacturing suitability and BOSL2-dependent geometry rendering were not validated. Historical exports are preserved unchanged.

## Migration and validation

- migration/file_manifest.tsv records every one of the 517 original regular files, original timestamp, SHA-256, destination or exclusion reason, and new SHA-256 where applicable.
- migration/path_changes.tsv records every repaired reference instance.
- migration/native_validation.txt records read-only KiCad CLI results. All eight original PCB files (including the empty project) had identical native board statistics; all six schematic netlists had identical components, library part data and nets.
- 380 original files retained; 342 are byte-for-byte unchanged. 38 source files changed only to rewrite model reference strings (including a commented OpenSCAD reference). All 103 footprint files retained. All active local PCB model references and literal active OpenSCAD asset references resolve.
- 137 original files excluded: 113 automatic backup ZIPs, 15 local preferences/cache files, five legacy backups, and four old library tables superseded by the project-local tables. They remain in QCWv4.tar.gz.

## GitHub / licence review

This is a private working tree, not a cleared public distribution. In particular libraries/licenses/SnapMagic_License.txt expressly restricts redistribution of individual vendor models. Do not upload the complete library tree (even to a hosted private repository) without checking permission and the terms for the supplied footprints, symbols and models. No new blanket licence has been applied. Publish your own separately verified assets or licensed combinations only after review.

The .gitignore excludes routine backup, lock and local preference files without suppressing manufacturing archives or original design source.
