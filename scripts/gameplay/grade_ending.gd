class_name GradeEnding
extends Node3D
## The key upgrade staged in the room (cutscenes.md, shots before the card). GradeFlow
## finds it in group "grade_ending": begin() when the key is bought, on_line(id) as
## each key line shows (subclasses stage their shots there), await finish() before the
## cutscene card. Every grade's staging ends the same way (cutscenes.md): slow motion,
## the cat sails past the camera with a stretched meow, then black.
## Child "Cat" (the flying tabby); PATCH's own cat ("Patch/Body/Cat", "CatHead") leaves
## his casing for it.

signal done

const CAT_SECONDS := 2.6
const FADE_SECONDS := 1.0

var keeps_music := false   ## The tune plays on into the staging (FINAL ACCELERATION speeds it up).
var _g: Node
var _finale := false
var _over := false

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("grade_ending")
    $Cat.visible = false

func begin() -> void:
    if _g.rig.current != GameEnums.Compass.N:
        _g.rig.turn(GameEnums.Compass.N)   # the camera turns back to the floor by itself

## Subclasses stage a shot for each key line id.
func on_line(_id: StringName) -> void:
    pass

## Await the end of the staging (runs the finale now if the lines went by quickly).
func finish() -> void:
    if not _finale:
        cat_and_fade()
    if not _over:
        await done

func cat_and_fade() -> void:
    if _finale:
        return
    _finale = true
    var cam: Camera3D = _g.camera()
    var cat: Node3D = $Cat
    cat.visible = true
    for n in ["Patch/Body/Cat", "Patch/Body/CatHead"]:
        var own := get_parent().get_node_or_null(n) as Node3D
        if own != null:
            own.visible = false
    cat.global_position = cam.global_position + cam.global_basis * Vector3(-0.55, 0.1, -0.45)
    Sound.play(&"meow_slow")
    var tw := create_tween().set_parallel()
    tw.tween_property(cat, "global_position", cam.global_position + cam.global_basis * Vector3(0.55, -0.05, -0.4), CAT_SECONDS)
    tw.tween_property(cat, "rotation_degrees:z", 200.0, CAT_SECONDS)
    await tw.finished
    await fade()

## Black over everything, then `done` (the card follows).
func fade() -> void:
    var rect := ColorRect.new()
    rect.color = Color(0, 0, 0, 0)
    rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    var layer := CanvasLayer.new()
    layer.layer = 50
    layer.add_child(rect)
    add_child(layer)
    await create_tween().tween_property(rect, "color:a", 1.0, FADE_SECONDS).finished
    _over = true
    done.emit()
