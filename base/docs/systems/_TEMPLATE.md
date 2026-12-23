# <System name>

> Owner: designer (spec) · scripter (server) · ui-engineer (client) · Status: draft | locked | shipped

## Purpose
One sentence: what the player gets.

## Player fantasy and feel
What it should feel like; the one moment that must have weight.

## Ownership
| Server owns | Client owns |
|---|---|
| | |

## API
`XService:Do(player, id): boolean`, ...

## Data
Profile keys (and migration if changed). Session-only state.

## Net channels
| Channel | Direction | Args (Guard) | Rate |
|---|---|---|---|

## Flow
1. ...

## Failure cases
Player leaves mid-action, data not loaded, full inventory, purchase retried twice, server shutdown.

## Exploits and how we stop them
Spam, forged ids, wrong types, teleport/position claims, race between two requests.

## Analytics
Custom events, funnel steps, economy sources/sinks this adds.

## Tunables (Config)
| Key | Value | Why |
|---|---|---|

## Must not
