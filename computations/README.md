# The computations

The programs, data and logs of the classifications, one folder for each order.  To read the results you do not need anything here: see the
[paper](../writing/addendum/addendum.pdf) and the [lists of fusion systems](../results/README.md).

| folder | groups of order | state | fusion systems |
|---|---|---|--:|
| [`order38`](order38/README.md) | 3^8 | complete (November 2026) | 305 |
| [`order39`](order39/README.md) | 3^9 | complete (December 2026) | 734 |
| [`order57`](order57/README.md) | 5^7 | complete (November 2026) | 147 |
| [`order76`](order76/README.md) | 7^6 | complete (November 2026) | 273 |
| [`families`](families/README.md) | the two infinite families; all fusion systems on the members of order 3^10 and on three groups of order 5^8 | complete (December 2026) | 44 + 46 |
| [`order58`](order58/README.md) | 5^8 | complete (December 2026) | 1 030 |
| [`order77`](order77/README.md) | 7^7 | complete (December 2026) | 219 |
| [`order310`](order310/README.md) | 3^10 | in progress: reduction to explicit lists of groups with proofs; the lists are being worked through | |
| [`small_orders`](small_orders/README.md) | the smaller orders 3^3, ..., 3^7, 5^3, ..., 5^6, 7^3, 7^4, 7^5, known from earlier articles | computed again (December 2026) | 418 |

## How a classification works

Every group S goes through three stages, described in Section 12 of the paper:

1. **Stage 1a** (`reduce.g` and its fast versions): elementary conditions for the existence of a saturated fusion system F with O_p(F) = 1 and O^p(F) = F.  It rejects almost all groups in a fraction of a second.
2. **Stage 1b** (`stage1b.g`): conditions that use the automorphism group of S.
3. **Stage 2** (`stage2.g`, `run_stage2_*.g`): the algorithm of Parker and Semeraro, which finds all fusion systems on S, up to isomorphism.

Each folder has the same structure: `scripts/`, `data/` (the outcome for every group; the fusion systems with generators in `data/systems/`), `logs/`, `validation/` (checks), and usually `RESULTS.md` with
one line for every fusion system.  The folders use programs of each other: the driver for Stage 2 is in `order38/scripts` and `order76/scripts`, and the rules for p = 5 and p = 7 are in `order58/scripts`.

## Running the programs

The programs need GAP 4.12 or later with the packages `SmallGrp`, `AutPGrp`, `anupq` and, for the order 3^8, `sglppow`, and the package `FusionSystems` of this repository.  Start them in their own
directory, for example

```bash
cd computations/order58/scripts && gap -q -b -o 4g -l ";../../../gap" -c 'WHICH := "5_4";' check_natural.g < /dev/null
```

## Names of files in old notes and logs

This folder was put together on 27 December 2026.  The programs have the new paths, but notes, logs and validation reports from before that day are records and still use the old names:

| old name | new name |
|---|---|
| `order38/`, `order39/`, `order57/`, `order58/`, `order76/`, `order77/`, `families/` | the same folder in `computations/` |
| `order38/addendum/`, `order38/addendum_v2/`, `order38/addendum_v3/` | `archive/writing/addendum_v1/`, `addendum_v2/`, `addendum_v3/` |
| `order38/paper/`, `order38/writeup/` | `archive/writing/paper_3_8/`, `report_3_8/` |
| `order39/addendum_39/`, `order39/writeup/` | `archive/writing/addendum_39/`, `drafts_3_9/` |
| `families/paper/` | `archive/writing/two_families/` |
| `FusionSystems.m`, `tests/`, `validation/` (in the main directory) | `magma/` |
| `fastfusion/`, `paper/` (in the main directory) | `archive/fastfusion/`, `archive/fastfusion/paper/` |
| `order39/scripts/publish.sh`, `order58/scripts/publish.sh`, `order76/scripts/make_dist.sh` | `archive/scripts/` |

In some old scripts `/tmp/scratch` stands for a temporary directory.

`publish.sh` is used by the session that maintains the repository.
