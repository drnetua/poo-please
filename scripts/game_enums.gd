class_name GameEnums
extends RefCounted
## Shared enums for Poo, Please. Kept in one place so the Defs stay short.

enum Compass { N, E, S, W }               ## Room sides (glossary rule 5).
enum RoomRole { WORK, SHOP, HANDIN }      ## N=work, W=shop, E=hand-in (rule 4).
enum Speaker { NONE, MANAGEMENT, PATCH }  ## Only these two have a voice (rule 14).
enum BeatKind { MESSAGE, REPORT, SCENE }  ## A line, a PATCH report, or a story scene.
