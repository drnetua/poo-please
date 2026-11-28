extends RefCounted
## DisplayModel: 1280x720 minimum, sizes that fit the screen, clamping saved sizes.

const HD := Vector2i(1920, 1080)

func run(t: Callable) -> void:
    var hd := DisplayModel.available(HD)
    t.call(hd == [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), HD],
        "1080p screen offers 720p..1080p, native not duplicated")
    var mac := DisplayModel.available(Vector2i(2560, 1600))
    t.call(mac.back() == Vector2i(2560, 1600) and mac.has(Vector2i(2560, 1440)),
        "16:10 native size is added after the 16:9 sizes that fit")
    t.call(not mac.has(Vector2i(3840, 2160)), "sizes larger than the screen are left out")
    t.call(DisplayModel.available(Vector2i(1024, 768)) == [DisplayModel.MIN_SIZE],
        "the 1280x720 minimum is always offered")
    t.call(DisplayModel.pick(HD, hd) == HD, "pick keeps an offered size")
    t.call(DisplayModel.pick(Vector2i(3840, 2160), hd) == HD,
        "pick clamps a saved size to the largest that fits")
    t.call(DisplayModel.pick(Vector2i(800, 600), hd) == DisplayModel.MIN_SIZE,
        "pick never goes below the minimum")
    t.call(DisplayModel.label(HD) == "1920 × 1080", "label format")
