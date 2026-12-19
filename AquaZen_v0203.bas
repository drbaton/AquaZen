' AquaZen v0.20.3 | TEN MEGA PRODUCTIONS
' 0 observer / 1 corydoras / 2 neon leader / 3 random guppy / 4 angelfish / arrows / SPACE / LMB clean / RMB feed / B background / I info / M mute / [ ] volume
' Compile-time audio assets: keep these two files beside this BAS.
' Soundtrack: Suno.ai. Bubble SFX: original procedural sound by TEN MEGA PRODUCTIONS.
$EMBED:'./music.mp3','AquaMusic'
$EMBED:'./AquaZen_bubbles_v4.wav','AquaBubbles'
OPTION _EXPLICIT
CONST SW = 1280, SH = 720, STATUS_H = 24
CONST WALL_SHADE_Y = (104 + SH - STATUS_H) / 2
CONST NB = 65, NF = 32, CW = 400, CH = 622, ROOTY = 665
CONST GRASS_ORIGIN_X = 170, GRASS_TOP = 48
CONST PI = 3.14159265
DIM wall AS LONG, wreck AS LONG
DIM bg AS LONG, i AS LONG, j AS LONG, x AS SINGLE, y AS SINGLE
CONST WALL_N = 3
DIM bgCache(1 TO WALL_N) AS LONG, gravelLayer AS LONG
DIM wallIndex AS LONG, activeWall AS LONG, wallLatch AS LONG
DIM t AS DOUBLE, dt AS DOUBLE, prev AS DOUBLE, stamp AS DOUBLE
DIM frames AS LONG, fps AS LONG, s AS STRING
DIM clusters AS LONG, n AS LONG, f AS LONG, leaf AS LONG, layer AS LONG
DIM cache(1 TO 3, 0 TO NF - 1) AS LONG
DIM cx(1 TO 3) AS SINGLE, cp(1 TO 3) AS SINGLE
DIM lx(1 TO 60) AS SINGLE, lh(1 TO 60) AS SINGLE, lw(1 TO 60) AS SINGLE
DIM lp(1 TO 60) AS SINGLE, ls(1 TO 60) AS SINGLE, lc(1 TO 60) AS LONG
CONST BW = 400, BH = 200
CONST BUBBLE_TYPES = 24, BUBBLE_SIZE = 20
DIM bubbleCache(0 TO BUBBLE_TYPES - 1) AS LONG
DIM bubbleKind(1 TO NB) AS LONG
DIM bubbleRadius AS SINGLE, wreckSmall AS LONG, wreckX AS LONG, wreckY AS LONG
' Red cherry shrimp: one tiny walker, cached poses, fixed route along the near deck.
CONST SHR_W = 124, SHR_H = 124, SHR_FRAMES = 8, SHR_JUMP = 8, SHR_NODES = 5
CONST SHR_ART_W = 100, SHR_ART_H = 54, SHR_ANCHOR_X = 45, SHR_ANCHOR_Y = 40
DIM shrimpCache(0 TO 1, 0 TO 1, 0 TO SHR_JUMP) AS LONG
DIM shrimpCropX(0 TO 1, 0 TO 1, 0 TO SHR_JUMP) AS LONG
DIM shrimpCropY(0 TO 1, 0 TO 1, 0 TO SHR_JUMP) AS LONG
DIM shrimpPathX(1 TO SHR_NODES) AS SINGLE, shrimpPathY(1 TO SHR_NODES) AS SINGLE
DIM shrimpPathDist(1 TO SHR_NODES) AS SINGLE
DIM shrimpNode AS LONG, shrimpSeg AS LONG, shrimpSlope AS LONG, shrimpFace AS LONG
DIM shrimpFrame AS LONG, shrimpDir AS LONG, shrimpState AS LONG
DIM shrimpX AS SINGLE, shrimpY AS SINGLE, shrimpDist AS SINGLE, shrimpTotal AS SINGLE
DIM shrimpFrac AS SINGLE, shrimpAnim AS SINGLE, shrimpClock AS SINGLE
DIM shrimpHopAge AS SINGLE, shrimpHopDur AS SINGLE, shrimpHopHeight AS SINGLE
DIM shrimpRiseDur AS SINGLE, shrimpFallDur AS SINGLE, shrimpHopStart AS SINGLE, shrimpHopEnd AS SINGLE
DIM shrimpHopSpan AS SINGLE, shrimpHopQ AS SINGLE
DIM shrimpJumpY AS SINGLE, shrimpSpeed AS SINGLE, shrimpTilt AS SINGLE
DIM shrimpArt AS LONG, shrimpBuildFrame AS LONG
' A single cropped sprite contains the two hornwort stems, behind the wreck.
CONST HW_FRAMES = 8, HW_W = 224, HW_H = 638, HW_X = 985, HW_ROOT_Y = 690
CONST HW_FRAME_TIME = .18
DIM hwCache(0 TO HW_FRAMES - 1) AS LONG
DIM hwCropX(0 TO HW_FRAMES - 1) AS LONG, hwCropY(0 TO HW_FRAMES - 1) AS LONG
DIM hwFrame AS LONG, hwPose AS SINGLE
' Third hornwort on the left: separate cropped cache, between grass and bushes.
CONST HW_LEFT_W = 124, HW_LEFT_H = 570, HW_LEFT_X = 290, HW_LEFT_ROOT_Y = 680
DIM hwLeftCache(0 TO HW_FRAMES - 1) AS LONG
DIM hwLeftCropX(0 TO HW_FRAMES - 1) AS LONG, hwLeftCropY(0 TO HW_FRAMES - 1) AS LONG
DIM hwLeftFrame AS LONG
DIM bushCache(1 TO 9, 0 TO NF - 1) AS LONG
DIM bushX(1 TO 9) AS SINGLE, bushY(1 TO 9) AS SINGLE, bushPhase(1 TO 9) AS SINGLE
DIM bushCount AS LONG, bi AS LONG, bn AS LONG, bj AS LONG
DIM ba(1 TO 18) AS SINGLE, bl(1 TO 18) AS SINGLE, bwid(1 TO 18) AS SINGLE
DIM bc(1 TO 18) AS LONG, bp(1 TO 18) AS SINGLE
DIM angle AS SINGLE, anim AS DOUBLE, elapsed AS DOUBLE
DIM bx(1 TO NB) AS SINGLE, by(1 TO NB) AS SINGLE, br(1 TO NB) AS SINGLE
DIM bs(1 TO NB) AS SINGLE
DIM a AS SINGLE, u AS SINGLE, v AS SINGLE, h AS SINGLE, c AS LONG
DIM r AS LONG, g AS LONG, b AS LONG, k AS LONG
CONST FISH_N = 10, FISH_W = 100, FISH_H = 50
CONST SCHOOL_HALF_X = 255, SCHOOL_MIN_X = 97.5
CONST FISH_BOTTOM = SH - STATUS_H - 100 - FISH_H / 2
CONST LEADER_BOTTOM = FISH_BOTTOM - 85 - 4
DIM individualSprite(1 TO FISH_N, 0 TO 19) AS LONG
DIM individualScale(1 TO FISH_N) AS SINGLE
DIM fishIndex AS LONG, spriteW AS LONG, spriteH AS LONG
DIM fishX(1 TO FISH_N) AS SINGLE, fishY(1 TO FISH_N) AS SINGLE
DIM offX(1 TO FISH_N) AS SINGLE, offY(1 TO FISH_N) AS SINGLE
DIM fishPhase(1 TO FISH_N) AS SINGLE, fishDelay(1 TO FISH_N) AS SINGLE
DIM fishFrame(1 TO FISH_N) AS LONG
DIM goalX(1 TO FISH_N) AS SINGLE, goalY(1 TO FISH_N) AS SINGLE
DIM formationClock AS SINGLE, artTemp AS LONG
DIM leaderX AS SINGLE, leaderY AS SINGLE, targetY AS SINGLE
DIM swimSpeed AS SINGLE, swimDir AS LONG, oldDir AS LONG
DIM turnAge AS SINGLE, verticalClock AS SINGLE, followGain AS SINGLE, turnMix AS SINGLE
DIM anchorSign AS SINGLE, localTurn AS SINGLE, fishScale AS SINGLE
DIM fi AS LONG, fx AS SINGLE, fy AS SINGLE, fishTick AS LONG
DIM fishDir(1 TO FISH_N) AS LONG, fishTurn(1 TO FISH_N) AS SINGLE
DIM turnLine AS SINGLE, allTurned AS LONG, stepX AS SINGLE
CONST CAT_W = 192, CAT_H = 96, DUST_N = 600
DIM catSprite(0 TO 63) AS LONG, catX AS SINGLE, catY AS SINGLE
DIM catDir AS LONG, catState AS LONG, catClock AS SINGLE, catAge AS SINGLE, catFrame AS LONG
DIM catTarget AS SINGLE, dustClock AS SINGLE, di AS LONG, dj AS LONG
DIM dustX(1 TO DUST_N) AS SINGLE, dustY(1 TO DUST_N) AS SINGLE
DIM dustVX(1 TO DUST_N) AS SINGLE, dustVY(1 TO DUST_N) AS SINGLE
DIM dustLife(1 TO DUST_N) AS SINGLE, dustMax(1 TO DUST_N) AS SINGLE
DIM dustKind(1 TO DUST_N) AS LONG, dustSize(1 TO DUST_N) AS LONG
DIM dustCache(0 TO 3, 2 TO 6, 0 TO 7) AS LONG
DIM dk AS LONG, ds AS LONG, da AS LONG, dustCol AS LONG
CONST SNAIL_W = 32, SNAIL_H = 40
DIM snailCache(0 TO 3, 0 TO 23) AS LONG
DIM snailX(1 TO 4) AS SINGLE, snailY(1 TO 4) AS SINGLE
DIM snailSpeed(1 TO 4) AS SINGLE, snailAge(1 TO 4) AS SINGLE
DIM snailWait(1 TO 4) AS SINGLE, snailBase(1 TO 4) AS SINGLE
DIM snailState(1 TO 4) AS LONG, snailCount AS LONG, si AS LONG, sf AS LONG, sk AS LONG
CONST GUPPY_N = 4, GUPPY_FRAMES = 36, TURN_TIME = .3
CONST GUPPY_YMAX = (SH - STATUS_H) / 2
DIM guppySprite(1 TO GUPPY_N, 0 TO GUPPY_FRAMES - 1) AS LONG
DIM guppyW(1 TO GUPPY_N) AS LONG, guppyH(1 TO GUPPY_N) AS LONG
DIM guppyX(1 TO GUPPY_N) AS SINGLE, guppyY(1 TO GUPPY_N) AS SINGLE
DIM guppyVX(1 TO GUPPY_N) AS SINGLE, guppyVY(1 TO GUPPY_N) AS SINGLE
DIM guppyGoalX(1 TO GUPPY_N) AS SINGLE, guppyGoalY(1 TO GUPPY_N) AS SINGLE
DIM guppyClock(1 TO GUPPY_N) AS SINGLE, guppySpeed(1 TO GUPPY_N) AS SINGLE
DIM guppyDir(1 TO GUPPY_N) AS LONG, guppyTurn(1 TO GUPPY_N) AS SINGLE
DIM guppyFrame(1 TO GUPPY_N) AS LONG, guppyDepth(1 TO GUPPY_N) AS LONG
DIM guppyPhase(1 TO GUPPY_N) AS SINGLE, gi AS LONG, gf AS LONG
DIM guppyFloat(1 TO GUPPY_N) AS LONG
CONST ANGEL_N = 2, ANGEL_FRAMES = 20
CONST ANGEL_TOP = (SH - STATUS_H) * .15, ANGEL_BOTTOM = (SH - STATUS_H) * .9
DIM angelSprite(1 TO ANGEL_N, 0 TO ANGEL_FRAMES - 1) AS LONG
DIM angelW(1 TO ANGEL_N) AS LONG, angelH(1 TO ANGEL_N) AS LONG
DIM angelX(1 TO ANGEL_N) AS SINGLE, angelY(1 TO ANGEL_N) AS SINGLE
DIM angelVX(1 TO ANGEL_N) AS SINGLE, angelVY(1 TO ANGEL_N) AS SINGLE
DIM angelGoalX(1 TO ANGEL_N) AS SINGLE, angelGoalY(1 TO ANGEL_N) AS SINGLE
DIM angelClock(1 TO ANGEL_N) AS SINGLE, angelSpeed(1 TO ANGEL_N) AS SINGLE
DIM angelDir(1 TO ANGEL_N) AS LONG, angelTurn(1 TO ANGEL_N) AS SINGLE
DIM angelFrame(1 TO ANGEL_N) AS LONG, angelDepth(1 TO ANGEL_N) AS LONG
DIM angelPhase(1 TO ANGEL_N) AS SINGLE, angelFloat(1 TO ANGEL_N) AS LONG
DIM ai AS LONG, af AS LONG, selectedAngel AS LONG
DIM playerMode AS LONG, requestedMode AS LONG, selectedGuppy AS LONG
DIM keyLatch(0 TO 4) AS LONG, spaceLatch AS LONG, spacePressed AS LONG
DIM controlX AS SINGLE, controlY AS SINGLE, moveLen AS SINGLE
DIM moveVX AS SINGLE, moveVY AS SINGLE, desiredVX AS SINGLE, desiredVY AS SINGLE
DIM catVX AS SINGLE, dummyVY AS SINGLE, wantDir AS LONG
DIM dist AS SINGLE, marginX AS SINGLE, marginY AS SINGLE
DIM schoolShiftY AS SINGLE, oldFishX AS SINGLE
' Manual school: every change of heading is a separate X waypoint.
CONST SCHOOL_TURN_CAP = 256
DIM schoolTurnX(0 TO SCHOOL_TURN_CAP - 1) AS SINGLE
DIM schoolTurnDir(0 TO SCHOOL_TURN_CAP - 1) AS LONG
DIM schoolTurnSeq AS LONG, turnSlot AS LONG, manualHeading AS LONG
DIM schoolNext(1 TO FISH_N) AS LONG, schoolTurning(1 TO FISH_N) AS LONG
DIM turnExtremeX AS SINGLE, turnDestX AS SINGLE, turnDist AS SINGLE
DIM chaseStep AS SINGLE, chaseSpeed AS SINGLE
DIM modeText AS STRING, guppyLabel(1 TO GUPPY_N) AS STRING
' Sprite alpha crops: store original-center offsets for every frame.
DIM grassCropX(1 TO 3, 0 TO NF - 1) AS LONG, grassCropY(1 TO 3, 0 TO NF - 1) AS LONG
DIM bushCropX(1 TO 9, 0 TO NF - 1) AS LONG, bushCropY(1 TO 9, 0 TO NF - 1) AS LONG
DIM bubbleCropX(0 TO BUBBLE_TYPES - 1) AS LONG, bubbleCropY(0 TO BUBBLE_TYPES - 1) AS LONG
DIM neonCropX(1 TO FISH_N, 0 TO 19) AS LONG, neonCropY(1 TO FISH_N, 0 TO 19) AS LONG
DIM neonW(1 TO FISH_N) AS LONG, neonH(1 TO FISH_N) AS LONG
DIM catCropX(0 TO 63) AS LONG, catCropY(0 TO 63) AS LONG
DIM guppyCropX(1 TO GUPPY_N, 0 TO GUPPY_FRAMES - 1) AS LONG, guppyCropY(1 TO GUPPY_N, 0 TO GUPPY_FRAMES - 1) AS LONG
DIM angelCropX(1 TO ANGEL_N, 0 TO ANGEL_FRAMES - 1) AS LONG, angelCropY(1 TO ANGEL_N, 0 TO ANGEL_FRAMES - 1) AS LONG
DIM dustCropX(0 TO 3, 2 TO 6, 0 TO 7) AS LONG, dustCropY(0 TO 3, 2 TO 6, 0 TO 7) AS LONG
DIM snailCropX(0 TO 3, 0 TO 23) AS LONG, snailCropY(0 TO 3, 0 TO 23) AS LONG
DIM wreckCropX AS LONG, wreckCropY AS LONG
DIM cropBefore AS _INTEGER64, cropAfter AS _INTEGER64
DIM ease035 AS DOUBLE, ease065 AS DOUBLE, ease16 AS DOUBLE, ease3 AS DOUBLE
CONST MUSIC_START_VOLUME = 20, SFX_START_VOLUME = 10, AUDIO_STEP = 5
CONST MUSIC_MIN_VOLUME = 10, MUSIC_MAX_VOLUME = 100, AUDIO_OFFSET = 10
DIM musicHandle AS LONG, bubbleSoundHandle AS LONG
DIM audioMuted AS LONG, audioLatch AS LONG
DIM musicVolume AS LONG, sfxVolume AS LONG, audioLessLatch AS LONG, audioMoreLatch AS LONG
DIM audioChanged AS LONG, audioText AS STRING
DIM infoPanel AS LONG, infoOpen AS LONG, infoLatch AS LONG
DIM escapeLatch AS LONG, exitGame AS LONG
' Front glass: five independent Gaussian algae colonies in one alpha bitmap.
CONST ALGAE_N = 5, ALGAE_MAX_R = 200, ALGAE_SIGMA = 70
' Maximum number of nonoverlapping y-band rectangles for five foci.
CONST GLASS_REGION_CAP = ALGAE_N * (2 * ALGAE_N - 1)
CONST ALGAE_INTERVAL = 1.1, CLEAN_RADIUS = 30
DIM algaeLayer AS LONG, algaeColor(0 TO 15) AS LONG
DIM algaeCX(1 TO ALGAE_N) AS LONG, algaeCY(1 TO ALGAE_N) AS LONG
DIM algaeMinX(1 TO ALGAE_N) AS LONG, algaeMinY(1 TO ALGAE_N) AS LONG
DIM algaeMaxX(1 TO ALGAE_N) AS LONG, algaeMaxY(1 TO ALGAE_N) AS LONG
DIM glassX1(1 TO GLASS_REGION_CAP) AS LONG, glassY1(1 TO GLASS_REGION_CAP) AS LONG
DIM glassX2(1 TO GLASS_REGION_CAP) AS LONG, glassY2(1 TO GLASS_REGION_CAP) AS LONG
DIM glassCount AS LONG, glassChanged AS LONG
DIM algaeClock AS DOUBLE, algaeRadius AS LONG, algaeDist AS SINGLE, algaeAngle AS SINGLE
DIM ag AS LONG, algaeX AS LONG, algaeY AS LONG
DIM algaeGrew AS LONG
DIM cleanHeld AS LONG, cleanDirty AS LONG
DIM mouseX AS LONG, mouseY AS LONG, cleanLastX AS LONG, cleanLastY AS LONG
' Food: fixed pool, cheap physics, and ten perception scans per second.
CONST FOOD_CAP = 200, FOOD_NOTICE2 = 900, FOOD_KEEP2 = 3600
CONST FOOD_INTERVAL = .1, FOOD_SCAN_INTERVAL = .1
CONST FOOD_GUPPY_ID = FISH_N, FOOD_ANGEL_ID = FISH_N + GUPPY_N
CONST FOOD_CAT_ID = FISH_N + GUPPY_N + ANGEL_N + 1
DIM SHARED foodLive(1 TO FOOD_CAP) AS LONG, foodGround(1 TO FOOD_CAP) AS LONG
DIM SHARED foodX(1 TO FOOD_CAP) AS SINGLE, foodY(1 TO FOOD_CAP) AS SINGLE
DIM SHARED foodFall(1 TO FOOD_CAP) AS SINGLE, foodDrift(1 TO FOOD_CAP) AS SINGLE, foodFloor(1 TO FOOD_CAP) AS SINGLE
DIM SHARED foodSize(1 TO FOOD_CAP) AS LONG, foodTint(1 TO FOOD_CAP) AS LONG
DIM SHARED foodPaint(0 TO 2) AS LONG, foodCount AS LONG, foodHigh AS LONG
DIM SHARED foodTarget(1 TO FOOD_CAT_ID) AS LONG
DIM feedHeld AS LONG, feedX AS SINGLE, feedClock AS DOUBLE, foodPollClock AS DOUBLE
DIM foodSlot AS LONG, eatID AS LONG, pursuingFood AS LONG, foodAimX AS SINGLE
DIM foodMinY AS SINGLE, foodMaxY AS SINGLE, foodDX AS SINGLE
SCREEN _NEWIMAGE(SW, SH, 32)
_TITLE "AquaZen v0.20.3 - Don't worry. Be a fish."
_SCREENMOVE _MIDDLE
RANDOMIZE TIMER
' Music starts immediately during loading; the bubble loop starts with the tank.
' Both files are read straight from the compiled executable, not from disk.
musicVolume = MUSIC_START_VOLUME
sfxVolume = SFX_START_VOLUME
LoadingScreen 0!, "Preparing music..."
musicHandle = _SNDOPEN(_EMBEDDED$("AquaMusic"), "MEMORY,STREAM")
IF musicHandle > 0 THEN
    _SNDVOL musicHandle, musicVolume / 100!
    _SNDLOOP musicHandle
END IF
LoadingScreen 0!, "Preparing bubble sounds..."
bubbleSoundHandle = _SNDOPEN(_EMBEDDED$("AquaBubbles"), "MEMORY")
IF bubbleSoundHandle > 0 THEN _SNDVOL bubbleSoundHandle, sfxVolume / 100!
audioText = AudioStatus$(musicHandle, bubbleSoundHandle, audioMuted, musicVolume, sfxVolume)
LoadingScreen 0!, "Preparing aquarium..."
' Cache all three rear scenes at startup. No decoding on a B key press.
FOR wallIndex = 1 TO WALL_N
    bgCache(wallIndex) = _NEWIMAGE(SW, SH, 32)
    _DEST bgCache(wallIndex)
    _BLEND
    FOR i = 0 TO SH - 1
        u = i / 104
        IF u > 1 THEN u = 1
        LINE (0, i)-(SW - 1, i), _RGB32(35 + (1 - 35) * u, 105 + (75 - 105) * u, 135 + (120 - 135) * u)
    NEXT
    SELECT CASE wallIndex
        CASE 1: wall = Wallpaper&
        CASE 2: wall = Wallpaper2&
        CASE 3: wall = Wallpaper3&
    END SELECT
    IF wall <> 0 THEN
        _PUTIMAGE (0, 104)-(1279, 695), wall
        FOR i = 0 TO 39
            LINE (0, 104 + i)-(1279, 104 + i), _RGBA32(1, 75, 120, 255 * (1 - i / 39))
        NEXT
        _FREEIMAGE wall
    END IF
    ' Same depth lighting as v0.19.5: full brightness above y=400,
    ' black opacity increases linearly to 50% at y=695.
    _BLEND
    FOR i = WALL_SHADE_Y TO SH - STATUS_H - 1
        LINE (0, i)-(SW - 1, i), _RGBA32(0, 0, 0, INT(255 * .50 * (i - WALL_SHADE_Y) / (SH - STATUS_H - 1 - WALL_SHADE_Y) + .5))
    NEXT
    LoadingScreen CSNG(1.4 * wallIndex / WALL_N), "Preparing wallpapers..."
NEXT
' Draw one shared transparent substrate layer, preserving the original
' random gravel geometry and air stone in every background.
gravelLayer = _NEWIMAGE(SW, SH, 32)
_DEST gravelLayer
_DONTBLEND
CLS , _RGBA32(0, 0, 0, 0)
_BLEND
' Substrate silhouette
FOR i = 0 TO SW - 1
    y = 665 + 6 * SIN(i / 150) + 3.5 * SIN(i / 49)
    LINE (i, y)-(i, SH - 1), _RGB32(73, 65, 53)
NEXT
 ' Gravel, back to front, with perspective
FOR j = 0 TO 34
    FOR i = 1 TO 135
        x = RND * SW
        y = 665 + j * 1.6 + 6 * SIN(x / 150) + 3.5 * SIN(x / 49) + RND * 2.5
        a = (2.5 + RND * 5) * (1 + j / 35)
        k = INT(RND * 4)
        SELECT CASE k
            CASE 0: r = 125: g = 110: b = 88
            CASE 1: r = 108: g = 111: b = 105
            CASE 2: r = 103: g = 82: b = 65
            CASE 3: r = 157: g = 145: b = 119
        END SELECT
        k = INT(RND * 31) - 15
        Pebble x, y, a, a * (.42 + RND * .25), CSNG(r + k), CSNG(g + k), CSNG(b + k)
    NEXT
    LoadingScreen CSNG((CSNG(2 + 8 * (j + 1) / 35)) * .72), "Preparing gravel..."
NEXT
' Air stone, partly buried in gravel
Pebble 1215, 680, 22, 7, 75, 87, 88
' Bake the identical gravel into all three rear caches once.
FOR wallIndex = 1 TO WALL_N
    _DEST bgCache(wallIndex)
    _BLEND
    _PUTIMAGE (0, 0), gravelLayer
NEXT
_DEST 0: _SOURCE 0
_FREEIMAGE gravelLayer
gravelLayer = 0
activeWall = 1 + INT(RND * WALL_N)
bg = bgCache(activeWall)
LoadingScreen CSNG((10!) * .72), "Preparing decorations..."
wreck = MakeWreck&
IF wreck <> 0 THEN
    wreckSmall = _NEWIMAGE(434, 381, 32)
    _DEST wreckSmall
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    _PUTIMAGE (0, 0)-(433, 380), wreck, wreckSmall
    _BLEND
    _DEST 0
    _FREEIMAGE wreck
    wreck = wreckSmall
    _SOURCE 0
    TrimAlpha wreck, wreckCropX, wreckCropY, cropBefore, cropAfter
END IF
wreckX = 743: wreckY = 690 - 381
' Generate both hornworts together once, with a tiny difference in their flex.
' Their main stem heights are 80% and 90% of the water height.
FOR hwFrame = 0 TO HW_FRAMES - 1
    hwCache(hwFrame) = _NEWIMAGE(HW_W, HW_H, 32)
    _DEST hwCache(hwFrame)
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    _BLEND
    hwPose = PI * hwFrame / (HW_FRAMES - 1)
    DrawHornwort 63!, CSNG(HW_H - 1), CSNG(.8 * (SH - STATUS_H)), -12!, CSNG(-5.4 * COS(hwPose - .12)), 0&
    DrawHornwort 148!, CSNG(HW_H - 1), CSNG(.9 * (SH - STATUS_H)), 13!, CSNG(-6 * COS(hwPose)), 1&
    _DEST 0: _SOURCE 0
    TrimAlpha hwCache(hwFrame), hwCropX(hwFrame), hwCropY(hwFrame), cropBefore, cropAfter
    ' 80% height, anchored near x=350, with a slightly different lean/phase.
    hwLeftCache(hwFrame) = _NEWIMAGE(HW_LEFT_W, HW_LEFT_H, 32)
    _DEST hwLeftCache(hwFrame)
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    _BLEND
    DrawHornwort 60!, CSNG(HW_LEFT_H - 1), CSNG(.8 * (SH - STATUS_H)), 5!, CSNG(-5.4 * COS(hwPose + .22)), 1&
    _DEST 0: _SOURCE 0
    TrimAlpha hwLeftCache(hwFrame), hwLeftCropX(hwFrame), hwLeftCropY(hwFrame), cropBefore, cropAfter
    LoadingScreen CSNG(7.2 + 1.4 * (hwFrame + 1) / HW_FRAMES), "Growing hornwort..."
NEXT
_DEST 0
' Cache complete clusters, including individual leaf phase offsets.
LoadingScreen CSNG((12!) * .72), "Growing aquatic plants..."
clusters = 1
FOR i = 1 TO clusters
    cx(i) = 220
    cp(i) = RND * 2 * PI
    n = 20 + INT(RND * 11)
    FOR leaf = 1 TO n
        layer = INT((leaf - 1) * 3 / n)
        lx(leaf) = GRASS_ORIGIN_X + (RND - .5) * 200
        lh(leaf) = .8 * (SH - STATUS_H) * (.9 + RND * .2)
        lw(leaf) = 3 + RND * 5
        lp(leaf) = (RND - .5) * .2 * PI
        ls(leaf) = (RND - .5) * 95
        lc(leaf) = _RGB32(22 + layer * 24 + RND * 13, 69 + layer * 36 + RND * 18, 30 + layer * 8 + RND * 12)
    NEXT
    FOR f = 0 TO NF - 1
        cache(i, f) = _NEWIMAGE(CW, CH, 32)
        _DEST cache(i, f)
        CLS , _RGBA32(0, 0, 0, 0)
        angle = 2 * PI * f / NF
        FOR leaf = 1 TO n
            Ribbon lx(leaf), lh(leaf), lw(leaf), ls(leaf), angle + lp(leaf), lc(leaf)
        NEXT
        _DEST 0: _SOURCE 0
        TrimAlpha cache(i, f), grassCropX(i, f), grassCropY(i, f), cropBefore, cropAfter
        LoadingScreen CSNG((CSNG(12 + 8 * (f + 1) / NF)) * .72), "Growing aquatic plants..."
    NEXT
NEXT
 ' Foreground rosettes: cache each complete plant, back leaves first.
bushCount = 0
FOR i = 1 TO 1
    bn = 6
    FOR bj = 1 TO bn
        bushCount = bushCount + 1
        bi = bushCount
        IF bj <= 2 THEN
            bushX(bi) = cx(1) - 50 + (bj - 1) * 100
        ELSEIF bj = 6 THEN
            bushX(bi) = wreckX + 137
        ELSE
            bushX(bi) = 335 + (bj - 3) * 65 + RND * 40 - 20
        END IF
        bushY(bi) = ROOTY + 10 + RND * 5
        IF bj = 6 THEN bushY(bi) = 690
        bushPhase(bi) = RND * 2 * PI
        n = 8 + INT(RND * 5)
        h = (SH - STATUS_H) * (.1 + RND * .15)
        IF bj <= 2 THEN h = (SH - STATUS_H) * (.2 + RND * .05)
        IF bj = 6 THEN h = (SH - STATUS_H) * (.15 + RND * .075)
        FOR leaf = 1 TO n
            layer = INT((leaf - 1) * 3 / n)
            ba(leaf) = (RND - .5) * 2.45
            bl(leaf) = h * (.72 + RND * .28)
            bwid(leaf) = bl(leaf) * (.085 + RND * .045)
            bp(leaf) = (RND - .5) * .2 * PI
            bc(leaf) = _RGB32(24 + layer * 24 + RND * 12, 72 + layer * 35 + RND * 18, 28 + layer * 10 + RND * 12)
        NEXT
        FOR f = 0 TO NF - 1
            bushCache(bi, f) = _NEWIMAGE(BW, BH, 32)
            _DEST bushCache(bi, f)
            CLS , _RGBA32(0, 0, 0, 0)
            angle = 2 * PI * f / NF
            FOR leaf = 1 TO n
                BroadLeaf CSNG(BW / 2), CSNG(BH - 5), bl(leaf), bwid(leaf), ba(leaf), angle + bp(leaf), bc(leaf)
            NEXT
            _DEST 0: _SOURCE 0
            TrimAlpha bushCache(bi, f), bushCropX(bi, f), bushCropY(bi, f), cropBefore, cropAfter
            LoadingScreen CSNG((CSNG(20 + 15 * ((bj - 1) * NF + f + 1) / (bn * NF))) * .72), "Growing aquatic plants..."
        NEXT
    NEXT
NEXT
_DEST 0
LoadingScreen CSNG((35!) * .72), "Preparing bubbles..."
' Cache bubble artwork once, preserving its alpha.
FOR k = 0 TO BUBBLE_TYPES - 1
    bubbleCache(k) = _NEWIMAGE(BUBBLE_SIZE, BUBBLE_SIZE, 32)
    _DEST bubbleCache(k)
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    u = k / (BUBBLE_TYPES - 1)
    bubbleRadius = 1.5 + 6 * u
    Oval 10!, 10!, bubbleRadius, bubbleRadius, _RGBA32(170 - 60 * u, 225 - 35 * u, 245 - 25 * u, 18 + 12 * u)
    CIRCLE (10, 10), bubbleRadius, _RGBA32(245 - 110 * u, 255 - 55 * u, 255 - 25 * u, 200 - 65 * u)
    Oval CSNG(10 - bubbleRadius * .38), CSNG(10 - bubbleRadius * .45), CSNG(.5 + bubbleRadius * .18), CSNG(.5 + bubbleRadius * .12), _RGBA32(245, 255, 255, 210 - 60 * u)
    _BLEND
    _DEST 0: _SOURCE 0
    TrimAlpha bubbleCache(k), bubbleCropX(k), bubbleCropY(k), cropBefore, cropAfter
NEXT
_DEST 0
FOR i = 1 TO NB
    bx(i) = 1215 + RND * 26 - 13
    by(i) = RND * 675
    bubbleKind(i) = INT(RND * BUBBLE_TYPES)
    br(i) = 1.5 + 6 * bubbleKind(i) / (BUBBLE_TYPES - 1)
    bs(i) = 25 + br(i) * 5 + RND * 12
NEXT
' Shared procedural fish artwork, generated only once.
LoadingScreen CSNG((37!) * .72), "Creating neon tetras..."
individualScale(1) = 1
FOR fishIndex = 2 TO FISH_N
    individualScale(fishIndex) = .85 + RND * .1
NEXT
FOR fishIndex = 1 TO FISH_N
    spriteW = INT(FISH_W * individualScale(fishIndex) + .5)
    spriteH = INT(FISH_H * individualScale(fishIndex) + .5)
    neonW(fishIndex) = spriteW: neonH(fishIndex) = spriteH
    ' Eight swimming poses + two turning poses. Opposite direction is mirrored.
    FOR gf = 0 TO 9
        IF gf < 8 THEN
            fi = gf: fishScale = 1
        ELSE
            fi = 16 + gf - 8
            IF gf = 8 THEN fishScale = .85 ELSE fishScale = .35
        END IF
        individualSprite(fishIndex, fi) = _NEWIMAGE(spriteW, spriteH, 32)
        artTemp = _NEWIMAGE(spriteW * 4, spriteH * 4, 32)
        _DEST artTemp
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        IF gf < 8 THEN
            DrawNeon fishScale, CSNG(2 * PI * gf / 8)
        ELSE
            DrawNeon fishScale, 0!
        END IF
        _DEST individualSprite(fishIndex, fi)
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        FishDownsample artTemp, individualSprite(fishIndex, fi)
        _FREEIMAGE artTemp
        _BLEND
        IF gf < 8 THEN j = gf + 8 ELSE j = 35 - fi
        individualSprite(fishIndex, j) = _NEWIMAGE(spriteW, spriteH, 32)
        MirrorFish individualSprite(fishIndex, fi), individualSprite(fishIndex, j)
        _DEST 0: _SOURCE 0
        TrimAlpha individualSprite(fishIndex, fi), neonCropX(fishIndex, fi), neonCropY(fishIndex, fi), cropBefore, cropAfter
        TrimAlpha individualSprite(fishIndex, j), neonCropX(fishIndex, j), neonCropY(fishIndex, j), cropBefore, cropAfter
        LoadingScreen CSNG((37 + 28 * ((fishIndex - 1) * 10 + gf + 1) / (FISH_N * 10)) * .72), "Creating neon tetras..."
    NEXT
NEXT
_DEST 0
LoadingScreen CSNG((65!) * .72), "Creating corydoras..."
FOR fi = 0 TO 31
    catSprite(fi) = _NEWIMAGE(CAT_W, CAT_H, 32)
    artTemp = _NEWIMAGE(CAT_W * 4, CAT_H * 4, 32)
    _DEST artTemp
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    DrawCory 1!, CSNG(2 * PI * (fi MOD 8) / 8), CLNG(fi \ 8)
    _DEST catSprite(fi)
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    FishDownsample artTemp, catSprite(fi)
    _FREEIMAGE artTemp
    _BLEND
    j = fi + 32
    catSprite(j) = _NEWIMAGE(CAT_W, CAT_H, 32)
    MirrorFish catSprite(fi), catSprite(j)
    _DEST 0: _SOURCE 0
    TrimAlpha catSprite(fi), catCropX(fi), catCropY(fi), cropBefore, cropAfter
    TrimAlpha catSprite(j), catCropX(j), catCropY(j), cropBefore, cropAfter
    LoadingScreen CSNG((65 + 27 * (fi + 1) / 32) * .72), "Creating corydoras..."
NEXT
LoadingScreen CSNG((92!) * .72), "Preparing sediment..."
FOR dk = 0 TO 3
    FOR ds = 2 TO 6
        FOR da = 0 TO 7
            dustCache(dk, ds, da) = _NEWIMAGE(28, 28, 32)
            _DEST dustCache(dk, ds, da)
            _DONTBLEND
            CLS , _RGBA32(0, 0, 0, 0)
            SELECT CASE dk
                CASE 0: dustCol = _RGBA32(125, 110, 88, 128 * da / 7)
                CASE 1: dustCol = _RGBA32(108, 111, 105, 128 * da / 7)
                CASE 2: dustCol = _RGBA32(103, 82, 65, 128 * da / 7)
                CASE 3: dustCol = _RGBA32(157, 145, 119, 128 * da / 7)
            END SELECT
            Oval 14!, 14!, CSNG(ds * 2), CSNG(ds * 2), dustCol
            _BLEND
            _DEST 0: _SOURCE 0
            IF da > 0 THEN TrimAlpha dustCache(dk, ds, da), dustCropX(dk, ds, da), dustCropY(dk, ds, da), cropBefore, cropAfter
        NEXT
    NEXT
NEXT
_DEST 0
LoadingScreen CSNG((94!) * .72), "Preparing snails..."
snailCount = 3 + INT(RND * 2)
FOR sk = 0 TO snailCount - 1
    FOR sf = 0 TO 23
        snailCache(sk, sf) = _NEWIMAGE(SNAIL_W, SNAIL_H, 32)
        artTemp = _NEWIMAGE(64, 80, 32)
    _DEST artTemp
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        DrawSnail sk, sf
        _DEST snailCache(sk, sf)
    CLS , _RGBA32(0, 0, 0, 0)
    _PUTIMAGE (0, 0)-(SNAIL_W - 1, SNAIL_H - 1), artTemp
    _FREEIMAGE artTemp
    _BLEND
        _DEST 0: _SOURCE 0
        TrimAlpha snailCache(sk, sf), snailCropX(sk, sf), snailCropY(sk, sf), cropBefore, cropAfter
        LoadingScreen CSNG((CSNG(94 + 5 * (sk * 24 + sf + 1) / (snailCount * 24))) * .72), "Preparing snails..."
    NEXT
NEXT
_DEST 0
FOR si = 1 TO snailCount
    snailBase(si) = 100 + (si - 1) * 1050 / (snailCount - 1) + RND * 40 - 20
    snailX(si) = snailBase(si): snailY(si) = 650
    snailSpeed(si) = 2 + RND * 3
    snailAge(si) = RND * 3
NEXT
catX = 600: catDir = -1: catTarget = 100 + RND * 1080: catClock = 4
IF catTarget > catX THEN catDir = 1
leaderX = SW - 80 - 2 * SCHOOL_HALF_X: leaderY = 330: targetY = 330
swimDir = -1: oldDir = -1: swimSpeed = 80
turnAge = 1: verticalClock = 3 + RND * 3
SchoolAnchors goalX(), goalY()
formationClock = 4 + RND * 4
FOR fi = 1 TO FISH_N
    offX(fi) = goalX(fi): offY(fi) = goalY(fi)
    fishDir(fi) = -1: fishTurn(fi) = 1
    fishPhase(fi) = RND * 8
    fishX(fi) = leaderX + offX(fi): fishY(fi) = leaderY + offY(fi)
NEXT
' Four male guppies, original procedural fan-tail art.
' 16 swim poses per direction; 4 intermediate turn poses.
' Mirror already downsampled sprites: no redundant supersampled rendering.
guppyLabel(1) = "Red": guppyLabel(2) = "Blue"
guppyLabel(3) = "Yellow": guppyLabel(4) = "Orange"
LoadingScreen 72!, "Creating guppies..."
FOR gi = 1 TO GUPPY_N
    fishScale = 1.2 + (gi - 1) * .2 / (GUPPY_N - 1)
    guppyW(gi) = INT(FISH_W * fishScale + .5)
    guppyH(gi) = INT(FISH_H * fishScale + .5)
    FOR gf = 0 TO 17
        IF gf < 16 THEN
            fi = gf: fishScale = 1
        ELSE
            fi = 32 + gf - 16
            IF gf = 16 THEN fishScale = .85 ELSE fishScale = .35
        END IF
        guppySprite(gi, fi) = _NEWIMAGE(guppyW(gi), guppyH(gi), 32)
        artTemp = _NEWIMAGE(guppyW(gi) * 4, guppyH(gi) * 4, 32)
        _DEST artTemp
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        DrawGuppy gi, fishScale, CSNG(2 * PI * (gf MOD 16) / 16)
        _DEST guppySprite(gi, fi)
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        FishDownsample artTemp, guppySprite(gi, fi)
        _FREEIMAGE artTemp
        _BLEND
        IF gf < 16 THEN j = gf + 16 ELSE j = 67 - fi
        guppySprite(gi, j) = _NEWIMAGE(guppyW(gi), guppyH(gi), 32)
        MirrorFish guppySprite(gi, fi), guppySprite(gi, j)
        _DEST 0: _SOURCE 0
        TrimAlpha guppySprite(gi, fi), guppyCropX(gi, fi), guppyCropY(gi, fi), cropBefore, cropAfter
        TrimAlpha guppySprite(gi, j), guppyCropX(gi, j), guppyCropY(gi, j), cropBefore, cropAfter
        LoadingScreen CSNG(72 + 17.5 * ((gi - 1) * 18 + gf + 1) / (GUPPY_N * 18)), "Creating " + guppyLabel(gi) + " guppy..."
    NEXT
    guppyX(gi) = 160 + (gi - 1) * 300 + RND * 80
    guppyY(gi) = 70 + RND * (GUPPY_YMAX - 140)
    guppyDir(gi) = 1 - 2 * INT(RND * 2)
    guppyVX(gi) = guppyDir(gi) * (40 + RND * 40)
    guppyTurn(gi) = 1
    guppyPhase(gi) = RND * 16
    guppyDepth(gi) = INT(RND * 2)
NEXT
_DEST 0
' Two silver angelfish, 8 swim poses per direction and four turn poses.
' Supersampled once at startup, mirrored after downsampling.
LoadingScreen 90!, "Creating angelfish..."
FOR ai = 1 TO ANGEL_N
    angelW(ai) = 126 + (ai - 1) * 10
    angelH(ai) = 164 + (ai - 1) * 12
    FOR af = 0 TO 9
        IF af < 8 THEN
            fi = af: fishScale = 1
        ELSE
            fi = 16 + af - 8
            IF af = 8 THEN fishScale = .85 ELSE fishScale = .35
        END IF
        angelSprite(ai, fi) = _NEWIMAGE(angelW(ai), angelH(ai), 32)
        artTemp = _NEWIMAGE(angelW(ai) * 4, angelH(ai) * 4, 32)
        _DEST artTemp
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        DrawAngel ai, fishScale, CSNG(2 * PI * (af MOD 8) / 8)
        _DEST angelSprite(ai, fi)
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        FishDownsample artTemp, angelSprite(ai, fi)
        _FREEIMAGE artTemp
        _BLEND
        IF af < 8 THEN j = af + 8 ELSE j = 35 - fi
        angelSprite(ai, j) = _NEWIMAGE(angelW(ai), angelH(ai), 32)
        MirrorFish angelSprite(ai, fi), angelSprite(ai, j)
        _DEST 0: _SOURCE 0
        TrimAlpha angelSprite(ai, fi), angelCropX(ai, fi), angelCropY(ai, fi), cropBefore, cropAfter
        TrimAlpha angelSprite(ai, j), angelCropX(ai, j), angelCropY(ai, j), cropBefore, cropAfter
        LoadingScreen CSNG(90 + 9 * ((ai - 1) * 10 + af + 1) / (ANGEL_N * 10)), "Creating angelfish..."
    NEXT
    angelX(ai) = 345 + (ai - 1) * 550 + RND * 50
    marginY = angelH(ai) / 2
    angelY(ai) = ANGEL_TOP + marginY + RND * (ANGEL_BOTTOM - ANGEL_TOP - 2 * marginY)
    angelDir(ai) = 1 - 2 * INT(RND * 2)
    angelVX(ai) = angelDir(ai) * (20 + RND * 15)
    angelTurn(ai) = 1
    angelPhase(ai) = RND * 8
    angelDepth(ai) = ai MOD 2   ' First angel behind wreck, second in front.
NEXT
_DEST 0
_SOURCE 0
' All completed sprites have already been trimmed, with original anchors preserved.
LoadingScreen 99.5!, "Preparing front glass..."
algaeLayer = _NEWIMAGE(SW, SH - STATUS_H, 32)
_DEST algaeLayer
_DONTBLEND
CLS , _RGBA32(0, 0, 0, 0)
_BLEND
_DEST 0
FOR ag = 0 TO 15
    ' Sixteen muted dark-to-light green shades, each at 50% alpha.
    algaeColor(ag) = _RGBA32(24 + (ag MOD 4) * 9 + (ag \ 4) * 3, 76 + (ag \ 4) * 18 + (ag MOD 4) * 5, 23 + (ag MOD 4) * 5 + (ag \ 4) * 2, 128)
NEXT
' Five randomized foci in horizontal bands. With radius 200, demanding
' disjoint 400x400 boxes is impossible in this tank. Positions are bounded
' and separated by jittered bands, and overlap is handled during rendering.
FOR ag = 1 TO ALGAE_N
    algaeCX(ag) = ALGAE_MAX_R + INT((SW - 2 * ALGAE_MAX_R) * (ag - 1 + .35 + RND * .30) / ALGAE_N)
    algaeCY(ag) = ALGAE_MAX_R + INT(RND * (SH - STATUS_H - 2 * ALGAE_MAX_R))
    ' Empty rectangle until the first algae dot.
    algaeMinX(ag) = 1: algaeMaxX(ag) = 0
    algaeMinY(ag) = 1: algaeMaxY(ag) = 0
NEXT
' Calibrated to the 434 x 381 untrimmed wreck sprite, not the alpha-cropped
' coordinates. These anchors sit on the visible near-side deck edge.
IF wreck <> 0 THEN
    LoadingScreen 99.6!, "Welcoming the cherry shrimp..."
    shrimpPathX(1) = 75: shrimpPathY(1) = 318
    shrimpPathX(2) = 178: shrimpPathY(2) = 249
    shrimpPathX(3) = 282: shrimpPathY(3) = 174
    shrimpPathX(4) = 337: shrimpPathY(4) = 126
    shrimpPathX(5) = 399: shrimpPathY(5) = 61
    FOR shrimpNode = 1 TO SHR_NODES
        shrimpPathX(shrimpNode) = shrimpPathX(shrimpNode) + wreckX
        shrimpPathY(shrimpNode) = shrimpPathY(shrimpNode) + wreckY
        IF shrimpNode > 1 THEN
            shrimpPathDist(shrimpNode) = shrimpPathDist(shrimpNode - 1) + SQR((shrimpPathX(shrimpNode) - shrimpPathX(shrimpNode - 1)) ^ 2 + (shrimpPathY(shrimpNode) - shrimpPathY(shrimpNode - 1)) ^ 2)
        END IF
    NEXT
    shrimpTotal = shrimpPathDist(SHR_NODES)
    shrimpArt = _NEWIMAGE(SHR_ART_W * 4, SHR_ART_H * 4, 32)
    FOR shrimpBuildFrame = 0 TO SHR_JUMP
        _DEST shrimpArt
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        DrawShrimpArt shrimpBuildFrame
        FOR shrimpSlope = 0 TO 1
            shrimpTilt = -(36 + 8 * shrimpSlope) * PI / 180
            FOR shrimpFace = 0 TO 1
                shrimpCache(shrimpSlope, shrimpFace, shrimpBuildFrame) = _NEWIMAGE(SHR_W, SHR_H, 32)
                ShrimpRotate shrimpArt, shrimpCache(shrimpSlope, shrimpFace, shrimpBuildFrame), shrimpTilt, CLNG(1 - 2 * shrimpFace)
                _DEST 0: _SOURCE 0
                TrimAlpha shrimpCache(shrimpSlope, shrimpFace, shrimpBuildFrame), shrimpCropX(shrimpSlope, shrimpFace, shrimpBuildFrame), shrimpCropY(shrimpSlope, shrimpFace, shrimpBuildFrame), cropBefore, cropAfter
            NEXT
        NEXT
    NEXT
    _FREEIMAGE shrimpArt
    shrimpArt = 0
    shrimpDist = shrimpTotal * (.25 + .5 * RND)
    shrimpDir = 1 - 2 * INT(RND * 2)
    shrimpSpeed = 23 + 5 * RND
    shrimpClock = 1.5 + 2.5 * RND
    shrimpState = 0
END IF
LoadingScreen 99.8!, "Preparing team info..."
BuildInfoPanel infoPanel
foodPaint(0) = _RGBA32(238, 210, 80, 191)
foodPaint(1) = _RGBA32(235, 113, 160, 191)
foodPaint(2) = _RGBA32(157, 90, 47, 191)
LoadingScreen 100!, "Ready!"
IF bubbleSoundHandle > 0 THEN _SNDLOOP bubbleSoundHandle
playerMode = 0: requestedMode = 0
anchorSign = swimDir
prev = TIMER(.001): stamp = prev
DO
    t = TIMER(.001): dt = t - prev: prev = t
    IF dt < 0 THEN dt = dt + 86400
    IF dt > .05 THEN dt = .05
    ease035 = 1 - EXP(-.35 * dt)
    ease065 = 1 - EXP(-.65 * dt)
    ease16 = 1 - EXP(-1.6 * dt)
    ease3 = 1 - EXP(-3 * dt)
    ' Edge-triggered global audio controls: both channels change by 5 percentage points.
    ' Keep the soundtrack 10 percentage points above SFX (music 10-100, SFX 0-90).
    ' M silences both without losing their selected levels.
    audioChanged = 0
    IF _KEYDOWN(109) OR _KEYDOWN(77) THEN
        IF audioLatch = 0 THEN
            audioMuted = NOT audioMuted: audioChanged = -1
        END IF
        audioLatch = -1
    ELSE
        audioLatch = 0
    END IF
    IF _KEYDOWN(91) THEN
        IF audioLessLatch = 0 THEN
            musicVolume = musicVolume - AUDIO_STEP
            IF musicVolume < MUSIC_MIN_VOLUME THEN musicVolume = MUSIC_MIN_VOLUME
            sfxVolume = musicVolume - AUDIO_OFFSET
            audioChanged = -1
        END IF
        audioLessLatch = -1
    ELSE
        audioLessLatch = 0
    END IF
    IF _KEYDOWN(93) THEN
        IF audioMoreLatch = 0 THEN
            musicVolume = musicVolume + AUDIO_STEP
            IF musicVolume > MUSIC_MAX_VOLUME THEN musicVolume = MUSIC_MAX_VOLUME
            sfxVolume = musicVolume - AUDIO_OFFSET
            audioChanged = -1
        END IF
        audioMoreLatch = -1
    ELSE
        audioMoreLatch = 0
    END IF
    IF audioChanged THEN
        IF musicHandle > 0 THEN
            IF audioMuted THEN
                _SNDVOL musicHandle, 0
            ELSE
                _SNDVOL musicHandle, musicVolume / 100!
            END IF
        END IF
        IF bubbleSoundHandle > 0 THEN
            IF audioMuted THEN
                _SNDVOL bubbleSoundHandle, 0
            ELSE
                _SNDVOL bubbleSoundHandle, sfxVolume / 100!
            END IF
        END IF
        audioText = AudioStatus$(musicHandle, bubbleSoundHandle, audioMuted, musicVolume, sfxVolume)
    END IF
    ' Team info overlay: I toggles it, ESC closes it before exiting the game.
    ' The aquarium remains live behind the overlay.
    IF _KEYDOWN(105) OR _KEYDOWN(73) THEN
        IF infoLatch = 0 THEN
            infoOpen = NOT infoOpen
            IF infoOpen THEN cleanHeld = 0: feedHeld = 0
        END IF
        infoLatch = -1
    ELSE
        infoLatch = 0
    END IF
    IF _KEYDOWN(27) THEN
        IF escapeLatch = 0 THEN
            IF infoOpen THEN
                infoOpen = 0
            ELSE
                exitGame = -1
            END IF
        END IF
        escapeLatch = -1
    ELSE
        escapeLatch = 0
    END IF
    ' B cycles the prebuilt rear scenes. Hold the key to change only once.
    IF _KEYDOWN(98) OR _KEYDOWN(66) THEN
        IF wallLatch = 0 AND infoOpen = 0 THEN
            activeWall = activeWall MOD WALL_N + 1
            bg = bgCache(activeWall)
        END IF
        wallLatch = -1
    ELSE
        wallLatch = 0
    END IF
    ' Edge-triggered selection. Holding a number never rerolls the guppy.
    requestedMode = playerMode
    FOR k = 0 TO 4
        IF _KEYDOWN(48 + k) THEN
            IF keyLatch(k) = 0 AND infoOpen = 0 THEN
                requestedMode = k
                IF k = 3 THEN
                    j = 1 + INT(RND * (GUPPY_N - 1))
                    IF selectedGuppy = 0 THEN
                        selectedGuppy = 1 + INT(RND * GUPPY_N)
                    ELSE
                        IF j >= selectedGuppy THEN j = j + 1
                        selectedGuppy = j
                    END IF
                ELSEIF k = 4 THEN
                    ' First selection random; subsequent presses switch to the other fish.
                    IF selectedAngel = 0 THEN
                        selectedAngel = 1 + INT(RND * ANGEL_N)
                    ELSE
                        selectedAngel = 3 - selectedAngel
                    END IF
                END IF
            END IF
            keyLatch(k) = -1
        ELSE
            keyLatch(k) = 0
        END IF
    NEXT
    IF requestedMode <> playerMode THEN
        ' Return the released fish to its existing AI without teleportation.
        IF playerMode = 1 THEN
            catState = 0: catAge = 0: catClock = 2 + RND * 5
            catTarget = 100 + RND * 1080: catDir = SGN(catTarget - catX)
            IF catDir = 0 THEN catDir = -1
        END IF
        IF playerMode = 2 THEN
            swimDir = fishDir(1): leaderY = fishY(1): targetY = leaderY
            IF targetY < 150 THEN targetY = 150
            IF targetY > LEADER_BOTTOM THEN targetY = LEADER_BOTTOM
            verticalClock = 3 + RND * 3
            FOR fi = 1 TO FISH_N
                fishDir(fi) = swimDir: fishTurn(fi) = 1
            NEXT
        END IF
        IF requestedMode = 1 THEN
            catVX = 0: catState = 3: catAge = 0: catClock = 0
        END IF
        IF requestedMode = 2 THEN
            ' Take over the current heading, even in the middle of an AI turn.
            manualHeading = fishDir(1)
            IF fishTurn(1) < TURN_TIME THEN manualHeading = -manualHeading
            moveVX = manualHeading * swimSpeed: moveVY = 0
            turnExtremeX = fishX(1)
            ' Event 1 carries over any unfinished observer-mode turn.
            schoolTurnSeq = 1
            schoolTurnX(1) = fishX(1)
            IF manualHeading <> swimDir OR fishTurn(1) < TURN_TIME THEN schoolTurnX(1) = turnLine
            schoolTurnDir(1) = manualHeading
            FOR fi = 2 TO FISH_N
                schoolNext(fi) = 2: schoolTurning(fi) = 0
                IF fishDir(fi) <> manualHeading THEN
                    schoolNext(fi) = 1
                    IF fishTurn(fi) < TURN_TIME THEN
                        schoolTurning(fi) = -1
                    ELSE
                        fishTurn(fi) = 1
                    END IF
                ELSE
                    fishTurn(fi) = 1
                END IF
            NEXT
        END IF
        playerMode = requestedMode
    END IF
    controlX = 0: controlY = 0
    IF infoOpen = 0 THEN
        IF _KEYDOWN(19200) THEN controlX = controlX - 1
        IF _KEYDOWN(19712) THEN controlX = controlX + 1
        IF _KEYDOWN(18432) THEN controlY = controlY - 1
        IF _KEYDOWN(20480) THEN controlY = controlY + 1
    END IF
    spacePressed = 0
    IF _KEYDOWN(32) THEN
        IF spaceLatch = 0 AND infoOpen = 0 THEN spacePressed = -1
        spaceLatch = -1
    ELSE
        spaceLatch = 0
    END IF
    ' Update food motion and refresh each fish's nearby target at 10 Hz.
    ' A target stays valid until eaten or until it leaves the local pursuit radius.
    IF foodCount > 0 THEN
        FoodAdvance CSNG(dt)
        foodPollClock = foodPollClock - dt
        IF foodPollClock <= 0 THEN
            foodPollClock = FOOD_SCAN_INTERVAL
            FOR fi = 1 TO FISH_N
                foodMaxY = FISH_BOTTOM
                IF playerMode = 2 AND fi = 1 THEN foodMaxY = LEADER_BOTTOM
                foodTarget(fi) = FoodPick&(foodTarget(fi), CSNG(fishX(fi) + fishDir(fi) * .285 * neonW(fi)), fishY(fi), CSNG(FISH_H / 2 - 9), CSNG(foodMaxY + 9), 0&)
            NEXT
            FOR gi = 1 TO GUPPY_N
                eatID = FOOD_GUPPY_ID + gi
                foodMinY = guppyH(gi) / 2 - 9
                foodMaxY = GUPPY_YMAX - guppyH(gi) / 2 + 9
                foodTarget(eatID) = FoodPick&(foodTarget(eatID), CSNG(guppyX(gi) + guppyDir(gi) * .318 * guppyW(gi)), guppyY(gi), foodMinY, foodMaxY, 0&)
            NEXT
            FOR ai = 1 TO ANGEL_N
                eatID = FOOD_ANGEL_ID + ai
                foodMinY = ANGEL_TOP + angelH(ai) / 2 - 9
                foodMaxY = ANGEL_BOTTOM - angelH(ai) / 2 + 9
                foodTarget(eatID) = FoodPick&(foodTarget(eatID), CSNG(angelX(ai) + angelDir(ai) * .346 * angelW(ai)), angelY(ai), foodMinY, foodMaxY, 0&)
            NEXT
            foodTarget(FOOD_CAT_ID) = FoodPick&(foodTarget(FOOD_CAT_ID), CSNG(catX + catDir * .4 * CAT_W), CSNG(catY + 13), 0!, CSNG(SH - STATUS_H), -1&)
        END IF
    END IF
    ' Update the school once, independently of its render layer.
    IF playerMode <> 2 THEN
        verticalClock = verticalClock - dt
        IF verticalClock <= 0 THEN
            targetY = targetY + (RND - .5) * 350
            IF targetY < 150 THEN targetY = 150
            IF targetY > LEADER_BOTTOM THEN targetY = LEADER_BOTTOM
            verticalClock = 3 + RND * 3
            swimSpeed = 60 + RND * 40
        END IF
        leaderY = leaderY + (targetY - leaderY) * ease065
        IF swimDir = -1 THEN turnLine = 125 ELSE turnLine = SW - 125
        formationClock = formationClock - dt
        IF formationClock <= 0 THEN
            SchoolAnchors goalX(), goalY()
            formationClock = 4 + RND * 4
        END IF
        allTurned = -1
        FOR fi = 1 TO FISH_N
            offX(fi) = offX(fi) + (goalX(fi) - offX(fi)) * ease035
            offY(fi) = offY(fi) + (goalY(fi) - offY(fi)) * ease035
            IF fishDir(fi) = swimDir THEN
                IF fishTurn(fi) >= .3 THEN
                    stepX = swimSpeed
                    IF fi > 1 AND fishDir(1) = swimDir THEN
                        fx = fishX(1) - swimDir * offX(fi)
                        stepX = swimSpeed + (fx - fishX(fi)) * swimDir * 2
                        IF stepX < 25 THEN stepX = 25
                        IF stepX > 145 THEN stepX = 145
                    END IF
                    ' Short local feeding excursions without changing the school heading.
                    foodSlot = foodTarget(fi)
                    IF foodSlot > 0 THEN
                        foodDX = foodX(foodSlot) - (fishX(fi) + fishDir(fi) * .285 * neonW(fi))
                        stepX = foodDX * swimDir * 4.5
                        IF foodGround(foodSlot) = 0 THEN stepX = stepX + foodDrift(foodSlot) * swimDir
                        IF stepX < -35 THEN stepX = -35
                        IF stepX > 125 THEN stepX = 125
                    END IF
                    oldFishX = fishX(fi)
                    fishX(fi) = fishX(fi) + swimDir * stepX * dt
                    IF (swimDir = -1 AND fishX(fi) <= turnLine) OR (swimDir = 1 AND fishX(fi) >= turnLine) THEN
                        IF (swimDir = -1 AND oldFishX >= turnLine) OR (swimDir = 1 AND oldFishX <= turnLine) THEN fishX(fi) = turnLine
                        fishTurn(fi) = 0
                    END IF
                ELSE
                    fishTurn(fi) = fishTurn(fi) + dt
                    IF fishTurn(fi) >= .3 THEN fishDir(fi) = -swimDir
                END IF
            ELSE
                fishX(fi) = fishX(fi) + fishDir(fi) * swimSpeed * .65 * dt
            END IF
            IF fishDir(fi) = swimDir THEN allTurned = 0
            fy = leaderY + offY(fi) + 4 * SIN(elapsed + fi)
            foodSlot = foodTarget(fi)
            IF foodSlot > 0 AND fishTurn(fi) >= TURN_TIME THEN
                fy = foodY(foodSlot)
                IF foodGround(foodSlot) = 0 THEN fy = fy + foodFall(foodSlot) / 3
                IF fy < FISH_H / 2 THEN fy = FISH_H / 2
            END IF
            IF fy > FISH_BOTTOM THEN fy = FISH_BOTTOM
            fishY(fi) = fishY(fi) + (fy - fishY(fi)) * ease3
            fishTick = INT(elapsed * 12 + fishPhase(fi)) MOD 8
            IF fishTurn(fi) < .3 THEN
                fishFrame(fi) = 16 + INT(fishTurn(fi) / .075)
                IF fishDir(fi) = 1 THEN fishFrame(fi) = 35 - fishFrame(fi)
            ELSE
                fishFrame(fi) = fishTick
                IF fishDir(fi) = 1 THEN fishFrame(fi) = fishTick + 8
            END IF
        NEXT
        IF allTurned THEN swimDir = -swimDir
    ELSE
        ' Player controls the leader. Each follower swims to the same X turn line
        ' before starting its own four-frame turn, just like observer mode.
        SwimForce moveVX, moveVY, controlX, controlY, 230!, CSNG(dt)
        fishX(1) = fishX(1) + moveVX * dt
        fishY(1) = fishY(1) + moveVY * dt
        BoundFish fishX(1), fishY(1), moveVX, moveVY, CSNG(FISH_W / 2), CSNG(SW - FISH_W / 2), CSNG(FISH_H / 2), CSNG(LEADER_BOTTOM)
        ' Track the actual extremal X, so inertia does not shift the turn line.
        IF manualHeading = -1 AND fishX(1) < turnExtremeX THEN turnExtremeX = fishX(1)
        IF manualHeading = 1 AND fishX(1) > turnExtremeX THEN turnExtremeX = fishX(1)
        wantDir = manualHeading
        IF ABS(moveVX) > 5 THEN wantDir = SGN(moveVX)
        IF fishTurn(1) >= TURN_TIME AND wantDir <> manualHeading THEN
            schoolTurnSeq = schoolTurnSeq + 1
            turnSlot = schoolTurnSeq MOD SCHOOL_TURN_CAP
            schoolTurnX(turnSlot) = turnExtremeX
            schoolTurnDir(turnSlot) = wantDir
            manualHeading = wantDir
            turnExtremeX = fishX(1)
        END IF
        UpdateFacing fishDir(1), fishTurn(1), manualHeading, CSNG(dt)
        formationClock = formationClock - dt
        IF formationClock <= 0 THEN
            SchoolAnchors goalX(), goalY()
            formationClock = 4 + RND * 4
        END IF
        schoolShiftY = 0
        IF fishY(1) < FISH_H / 2 + 89 THEN schoolShiftY = FISH_H / 2 + 89 - fishY(1)
        chaseSpeed = ABS(moveVX) + 32
        IF chaseSpeed < 75 THEN chaseSpeed = 75
        IF chaseSpeed > 145 THEN chaseSpeed = 145
        chaseStep = chaseSpeed * dt
        FOR fi = 1 TO FISH_N
            offX(fi) = offX(fi) + (goalX(fi) - offX(fi)) * ease035
            offY(fi) = offY(fi) + (goalY(fi) - offY(fi)) * ease035
            IF fi > 1 THEN
                ' A ring buffer preserves multiple pending turns per follower.
                ' Only after >256 queued turns can stale entries be discarded.
                IF schoolTurnSeq - schoolNext(fi) >= SCHOOL_TURN_CAP THEN
                    schoolNext(fi) = schoolTurnSeq - SCHOOL_TURN_CAP + 1
                    schoolTurning(fi) = 0: fishTurn(fi) = 1
                END IF
                IF schoolNext(fi) <= schoolTurnSeq THEN
                    turnSlot = schoolNext(fi) MOD SCHOOL_TURN_CAP
                    turnDestX = schoolTurnX(turnSlot)
                    IF schoolTurning(fi) THEN
                        ' Hold at the exact X line until the turn animation ends.
                        fishTurn(fi) = fishTurn(fi) + dt
                        IF fishTurn(fi) >= TURN_TIME THEN
                            fishDir(fi) = schoolTurnDir(turnSlot)
                            fishTurn(fi) = 1: schoolTurning(fi) = 0
                            schoolNext(fi) = schoolNext(fi) + 1
                        END IF
                    ELSE
                        turnDist = turnDestX - fishX(fi)
                        IF ABS(turnDist) <= chaseStep THEN
                            fishX(fi) = turnDestX
                            IF fishDir(fi) <> schoolTurnDir(turnSlot) THEN
                                fishTurn(fi) = 0: schoolTurning(fi) = -1
                            ELSE
                                ' This fish already faces the outgoing direction.
                                fishTurn(fi) = 1
                                schoolNext(fi) = schoolNext(fi) + 1
                            END IF
                        ELSE
                            fishX(fi) = fishX(fi) + SGN(turnDist) * chaseStep
                        END IF
                    END IF
                ELSE
                    ' Only after completing all turns may a follower seek
                    ' its new anchor. Do not mirror anchors mid-turn.
                    fx = fishX(1) - manualHeading * offX(fi)
                    IF fx < FISH_W / 2 THEN fx = FISH_W / 2
                    IF fx > SW - FISH_W / 2 THEN fx = SW - FISH_W / 2
                    ' Avoid swimming tail-first while a turning leader is still close.
                    turnDist = fx - fishX(fi)
                    foodSlot = foodTarget(fi)
                    IF foodSlot > 0 THEN
                        ' Only free followers can make small feeding excursions.
                        turnDist = foodX(foodSlot) - (fishX(fi) + fishDir(fi) * .285 * neonW(fi))
                        stepX = turnDist * 4.5
                        IF foodGround(foodSlot) = 0 THEN stepX = stepX + foodDrift(foodSlot)
                        IF ABS(stepX) > chaseSpeed THEN stepX = SGN(stepX) * chaseSpeed
                        IF stepX * fishDir(fi) < -35 THEN stepX = -35 * fishDir(fi)
                        fishX(fi) = fishX(fi) + stepX * dt
                        IF fishX(fi) < FISH_W / 2 THEN fishX(fi) = FISH_W / 2
                        IF fishX(fi) > SW - FISH_W / 2 THEN fishX(fi) = SW - FISH_W / 2
                    ELSEIF turnDist * fishDir(fi) > 0 THEN
                        stepX = turnDist * ease3
                        IF ABS(stepX) > chaseStep THEN stepX = SGN(stepX) * chaseStep
                        fishX(fi) = fishX(fi) + stepX
                    END IF
                END IF
                fy = fishY(1) + offY(fi) + schoolShiftY + 4 * SIN(elapsed + fi)
                ' In manual leader mode, pending X turn waypoints retain priority.
                foodSlot = foodTarget(fi)
                IF foodSlot > 0 AND schoolNext(fi) > schoolTurnSeq AND fishTurn(fi) >= TURN_TIME THEN
                    fy = foodY(foodSlot)
                    IF foodGround(foodSlot) = 0 THEN fy = fy + foodFall(foodSlot) / 3
                END IF
                IF fy < FISH_H / 2 THEN fy = FISH_H / 2
                IF fy > FISH_BOTTOM THEN fy = FISH_BOTTOM
                fishY(fi) = fishY(fi) + (fy - fishY(fi)) * ease3
            END IF
            fishTick = INT(elapsed * 12 + fishPhase(fi)) MOD 8
            fishFrame(fi) = SwimFrame&(fishDir(fi), fishTurn(fi), fishTick, 8)
        NEXT
    END IF
    IF foodCount > 0 THEN
        FOR fi = 1 TO FISH_N
            IF foodTarget(fi) > 0 THEN FoodBite fi, CSNG(fishX(fi) + fishDir(fi) * .285 * neonW(fi)), fishY(fi), 9!
        NEXT
    END IF
    ' Guppies: independent goals, gentle drifting and occasional hovering.
    FOR gi = 1 TO GUPPY_N
        marginX = guppyW(gi) / 2: marginY = guppyH(gi) / 2
        eatID = FOOD_GUPPY_ID + gi
        foodSlot = foodTarget(eatID)
        pursuingFood = 0
        IF playerMode = 3 AND gi = selectedGuppy THEN
            SwimForce guppyVX(gi), guppyVY(gi), controlX, controlY, 195!, CSNG(dt)
            guppyClock(gi) = 0
        ELSE
            guppyClock(gi) = guppyClock(gi) - dt
            IF guppyClock(gi) <= 0 THEN
                guppyGoalX(gi) = marginX + RND * (SW - 2 * marginX)
                guppyGoalY(gi) = marginY + RND * (GUPPY_YMAX - 2 * marginY)
                guppySpeed(gi) = 40 + RND * 40
                guppyFloat(gi) = 0
                IF RND < .18 THEN
                    guppyFloat(gi) = -1: guppyClock(gi) = 1 + RND * 2
                ELSE
                    guppyClock(gi) = 4 + RND * 6
                END IF
                guppyDepth(gi) = INT(RND * 2)
            END IF
            fx = guppyGoalX(gi) - guppyX(gi)
            fy = guppyGoalY(gi) - guppyY(gi)
            dist = SQR(fx * fx + fy * fy)
            desiredVX = 0: desiredVY = 0
            IF guppyFloat(gi) THEN
                desiredVY = 3 * SIN(elapsed + gi)
            ELSEIF dist > 5 THEN
                moveLen = guppySpeed(gi)
                IF dist < 40 THEN moveLen = moveLen * dist / 40
                desiredVX = fx / dist * moveLen
                desiredVY = fy / dist * moveLen
            END IF
            IF foodSlot > 0 THEN
                pursuingFood = -1
                FoodSteer foodSlot, guppyX(gi), guppyY(gi), CSNG(.318 * guppyW(gi)), guppyDir(gi), 100!, desiredVX, desiredVY
                guppyVX(gi) = guppyVX(gi) + (desiredVX - guppyVX(gi)) * ease3
                guppyVY(gi) = guppyVY(gi) + (desiredVY - guppyVY(gi)) * ease3
            ELSE
                guppyVX(gi) = guppyVX(gi) + (desiredVX - guppyVX(gi)) * ease16
                guppyVY(gi) = guppyVY(gi) + (desiredVY - guppyVY(gi)) * ease16
            END IF
        END IF
        guppyX(gi) = guppyX(gi) + guppyVX(gi) * dt
        guppyY(gi) = guppyY(gi) + guppyVY(gi) * dt
        BoundFish guppyX(gi), guppyY(gi), guppyVX(gi), guppyVY(gi), marginX, CSNG(SW - marginX), marginY, CSNG(GUPPY_YMAX - marginY)
        wantDir = guppyDir(gi)
        IF ABS(guppyVX(gi)) > 5 THEN wantDir = SGN(guppyVX(gi))
        IF pursuingFood THEN
            wantDir = guppyDir(gi)
            IF ABS(foodX(foodSlot) - guppyX(gi)) > 3 THEN wantDir = SGN(foodX(foodSlot) - guppyX(gi))
        END IF
        UpdateFacing guppyDir(gi), guppyTurn(gi), wantDir, CSNG(dt)
        IF foodSlot > 0 THEN FoodBite eatID, CSNG(guppyX(gi) + guppyDir(gi) * .318 * guppyW(gi)), guppyY(gi), 9!
        gf = INT(elapsed * (14 + gi) + guppyPhase(gi)) MOD 16
        guppyFrame(gi) = SwimFrame&(guppyDir(gi), guppyTurn(gi), gf, 16)
    NEXT
    ' Angelfish: slow independent cruising, occasional hovering.
    ' The whole sprite stays between 15% and 90% of screen-space water depth.
    FOR ai = 1 TO ANGEL_N
        marginX = angelW(ai) / 2: marginY = angelH(ai) / 2
        eatID = FOOD_ANGEL_ID + ai
        foodSlot = foodTarget(eatID)
        pursuingFood = 0
        IF playerMode = 4 AND ai = selectedAngel THEN
            AngelForce angelVX(ai), angelVY(ai), controlX, controlY, CSNG(dt)
            angelClock(ai) = 0
        ELSE
            angelClock(ai) = angelClock(ai) - dt
            IF angelClock(ai) <= 0 THEN
                angelGoalX(ai) = marginX + RND * (SW - 2 * marginX)
                angelGoalY(ai) = ANGEL_TOP + marginY + RND * (ANGEL_BOTTOM - ANGEL_TOP - 2 * marginY)
                angelSpeed(ai) = 20 + RND * 15
                angelFloat(ai) = 0
                IF RND < .25 THEN
                    angelFloat(ai) = -1: angelClock(ai) = 2 + RND * 4
                ELSE
                    angelClock(ai) = 9 + RND * 12
                END IF
            END IF
            fx = angelGoalX(ai) - angelX(ai)
            fy = angelGoalY(ai) - angelY(ai)
            dist = SQR(fx * fx + fy * fy)
            desiredVX = 0: desiredVY = 0
            IF angelFloat(ai) THEN
                desiredVY = 1.6 * SIN(elapsed * .6 + ai)
            ELSEIF dist > 3 THEN
                moveLen = angelSpeed(ai)
                IF dist < 28 THEN moveLen = moveLen * dist / 28
                desiredVX = fx / dist * moveLen
                desiredVY = fy / dist * moveLen
            END IF
            IF foodSlot > 0 THEN
                pursuingFood = -1
                FoodSteer foodSlot, angelX(ai), angelY(ai), CSNG(.346 * angelW(ai)), angelDir(ai), 75!, desiredVX, desiredVY
                angelVX(ai) = angelVX(ai) + (desiredVX - angelVX(ai)) * ease3
                angelVY(ai) = angelVY(ai) + (desiredVY - angelVY(ai)) * ease3
            ELSE
                angelVX(ai) = angelVX(ai) + (desiredVX - angelVX(ai)) * ease065
                angelVY(ai) = angelVY(ai) + (desiredVY - angelVY(ai)) * ease065
            END IF
        END IF
        angelX(ai) = angelX(ai) + angelVX(ai) * dt
        angelY(ai) = angelY(ai) + angelVY(ai) * dt
        BoundFish angelX(ai), angelY(ai), angelVX(ai), angelVY(ai), marginX, CSNG(SW - marginX), CSNG(ANGEL_TOP + marginY), CSNG(ANGEL_BOTTOM - marginY)
        wantDir = angelDir(ai)
        IF ABS(angelVX(ai)) > 2.5 THEN wantDir = SGN(angelVX(ai))
        IF pursuingFood THEN
            wantDir = angelDir(ai)
            IF ABS(foodX(foodSlot) - angelX(ai)) > 3 THEN wantDir = SGN(foodX(foodSlot) - angelX(ai))
        END IF
        UpdateFacing angelDir(ai), angelTurn(ai), wantDir, CSNG(dt)
        IF foodSlot > 0 THEN FoodBite eatID, CSNG(angelX(ai) + angelDir(ai) * .346 * angelW(ai)), angelY(ai), 9!
        af = INT(elapsed * (5.5 + ai * .35) + angelPhase(ai)) MOD 8
        angelFrame(ai) = SwimFrame&(angelDir(ai), angelTurn(ai), af, 8)
    NEXT
    ' Corydoras: swim, forage, tail flutter, rest.
    catAge = catAge + dt: catClock = catClock - dt
    IF playerMode = 1 THEN
        dummyVY = 0
        SwimForce catVX, dummyVY, controlX, 0!, 100!, CSNG(dt)
        catX = catX + catVX * dt
        IF catX < CAT_W / 2 THEN catX = CAT_W / 2: catVX = 0
        IF catX > SW - CAT_W / 2 THEN catX = SW - CAT_W / 2: catVX = 0
        IF ABS(catVX) > 3 THEN catDir = SGN(catVX)
        IF spacePressed THEN
            catState = 2: catAge = 0: catClock = .85: dustClock = 0
        END IF
        IF catState <> 2 OR catClock <= 0 THEN
            IF ABS(catVX) > 3 THEN j = 0 ELSE j = 3
            IF catState <> j THEN catAge = 0
            catState = j
        END IF
    ELSEIF foodTarget(FOOD_CAT_ID) > 0 THEN
        ' Bottom feeder: approach a settled flake with its low, forward mouth.
        foodSlot = foodTarget(FOOD_CAT_ID)
        IF ABS(foodX(foodSlot) - catX) > 3 THEN catDir = SGN(foodX(foodSlot) - catX)
        foodAimX = foodX(foodSlot) - catDir * .4 * CAT_W
        IF foodAimX < CAT_W / 2 THEN foodAimX = CAT_W / 2
        IF foodAimX > SW - CAT_W / 2 THEN foodAimX = SW - CAT_W / 2
        foodDX = foodAimX - catX
        stepX = 64 * dt
        IF ABS(foodDX) <= stepX THEN
            catX = foodAimX
            IF catState <> 1 THEN catAge = 0
            catState = 1
        ELSE
            catX = catX + SGN(foodDX) * stepX
            IF catState <> 0 THEN catAge = 0
            catState = 0
        END IF
        catClock = .8: catTarget = foodAimX
    ELSEIF catState = 0 THEN
        catX = catX + catDir * 42 * dt
        IF ABS(catX - catTarget) < 3 OR catClock <= 0 THEN catState = 1: catClock = 1.5 + RND * 3: catAge = 0
    ELSEIF catClock <= 0 THEN
        catState = (catState + 1) MOD 4: catAge = 0
        SELECT CASE catState
            CASE 0
                catTarget = 80 + RND * 1120: catDir = -1
                IF catTarget > catX THEN catDir = 1
                catClock = 2 + RND * 7
            CASE 2: catClock = .65 + RND * .5: dustClock = 0
            CASE 3: catClock = 1 + RND * 3
        END SELECT
    END IF
    ' Body belly is approximately 22 pixels below the sprite center.
    catY = SH - STATUS_H - 22 - 7.5 + 2.5 * SIN(catX / 150)
    IF foodTarget(FOOD_CAT_ID) > 0 THEN FoodBite CLNG(FOOD_CAT_ID), CSNG(catX + catDir * .4 * CAT_W), CSNG(catY + 13), 12!
    catFrame = catState * 8 + INT(catAge * 10) MOD 8
    IF catState = 2 THEN catFrame = 16 + INT(catAge * 22) MOD 8
    IF catDir = 1 THEN catFrame = catFrame + 32
    IF catState = 2 THEN
        dustClock = dustClock - dt
        IF dustClock <= 0 THEN
            dustClock = .12
            FOR dj = 1 TO 18
                FOR di = 1 TO DUST_N
                    IF dustLife(di) <= 0 THEN
                        dustX(di) = catX - catDir * (68 + (RND - .5) * 16 * SQR(6))
                        dustY(di) = catY + 20
                        dustVX(di) = (RND * 24 - 12) * SQR(6): dustVY(di) = (10 + RND * 20) * SQR(6)
                        dustMax(di) = 1.5 + RND * 1.5: dustLife(di) = dustMax(di)
                        dustKind(di) = INT(RND * 4): dustSize(di) = 2 + INT(RND * 5)
                        EXIT FOR
                    END IF
                NEXT
            NEXT
        END IF
    END IF
    FOR di = 1 TO DUST_N
        IF dustLife(di) > 0 THEN
            dustLife(di) = dustLife(di) - dt
            dustX(di) = dustX(di) + dustVX(di) * dt: dustY(di) = dustY(di) - dustVY(di) * dt
        END IF
    NEXT
    FOR si = 1 TO snailCount
        snailAge(si) = snailAge(si) + dt
        SELECT CASE snailState(si)
            CASE 0
                snailY(si) = snailY(si) - snailSpeed(si) * dt
                snailX(si) = snailBase(si) + 12 * SIN(snailAge(si) * .15)
                IF snailY(si) <= 22 THEN snailY(si) = 22: snailState(si) = 1: snailAge(si) = 0
            CASE 1
                IF snailAge(si) >= .8 THEN snailState(si) = 2: snailAge(si) = 0
            CASE 2
                snailY(si) = snailY(si) + (25 + 3 * si) * dt
                snailX(si) = snailX(si) + 4 * SIN(snailAge(si) * 2) * dt
                IF snailY(si) >= 650 THEN snailY(si) = 650: snailState(si) = 3: snailAge(si) = 0: snailWait(si) = 3 + RND * 5
            CASE 3
                IF snailAge(si) >= snailWait(si) THEN snailState(si) = 0: snailAge(si) = 0: snailBase(si) = snailX(si)
        END SELECT
    NEXT
    ' Grow new dots according to simulated seconds, not the frame rate.
    ' A Box-Muller sample gives the requested radial Gaussian concentration.
    algaeClock = algaeClock + dt
    algaeGrew = 0: glassChanged = 0
    DO WHILE algaeClock >= ALGAE_INTERVAL
        algaeClock = algaeClock - ALGAE_INTERVAL
        algaeGrew = -1: glassChanged = -1
        _DEST algaeLayer
        _DONTBLEND
        FOR ag = 1 TO ALGAE_N
            algaeRadius = 1 + INT(RND * 4)
            DO
                algaeDist = ALGAE_SIGMA * SQR(-2 * LOG(1 - RND))
            LOOP UNTIL algaeDist <= ALGAE_MAX_R - algaeRadius - 1
            algaeAngle = RND * 2 * PI
            algaeX = INT(algaeCX(ag) + algaeDist * COS(algaeAngle) + .5)
            algaeY = INT(algaeCY(ag) + algaeDist * SIN(algaeAngle) + .5)
            Oval CSNG(algaeX), CSNG(algaeY), CSNG(algaeRadius), CSNG(algaeRadius), algaeColor(INT(RND * 16))
            ' Original alpha is replaced, not accumulated, so overlaps stay at 50%.
            IF algaeMaxX(ag) < algaeMinX(ag) THEN
                algaeMinX(ag) = algaeX - algaeRadius: algaeMaxX(ag) = algaeX + algaeRadius
                algaeMinY(ag) = algaeY - algaeRadius: algaeMaxY(ag) = algaeY + algaeRadius
            ELSE
                IF algaeX - algaeRadius < algaeMinX(ag) THEN algaeMinX(ag) = algaeX - algaeRadius
                IF algaeX + algaeRadius > algaeMaxX(ag) THEN algaeMaxX(ag) = algaeX + algaeRadius
                IF algaeY - algaeRadius < algaeMinY(ag) THEN algaeMinY(ag) = algaeY - algaeRadius
                IF algaeY + algaeRadius > algaeMaxY(ag) THEN algaeMaxY(ag) = algaeY + algaeRadius
            END IF
        NEXT
        _BLEND
        _DEST 0
    LOOP
    ' Drain mouse events and erase continuous brush strokes on the front glass.
    DO WHILE _MOUSEINPUT
        mouseX = _MOUSEX: mouseY = _MOUSEY
        IF infoOpen = 0 AND _MOUSEBUTTON(1) AND mouseX >= 0 AND mouseX < SW AND mouseY >= 0 AND mouseY < SH - STATUS_H THEN
            IF cleanHeld THEN
                CleanGlass algaeLayer, cleanLastX, cleanLastY, mouseX, mouseY
            ELSE
                CleanGlass algaeLayer, mouseX, mouseY, mouseX, mouseY
            END IF
            cleanHeld = -1: cleanDirty = -1
            cleanLastX = mouseX: cleanLastY = mouseY
        ELSE
            cleanHeld = 0
        END IF
        ' RMB sets the feeding X; a click immediately drops two flakes.
        IF infoOpen = 0 AND _MOUSEBUTTON(2) AND mouseX >= 0 AND mouseX < SW AND mouseY >= 0 AND mouseY < SH - STATUS_H THEN
            feedX = mouseX
            IF feedHeld = 0 THEN
                FoodSpawn feedX
                FoodSpawn feedX
                feedClock = FOOD_INTERVAL
            END IF
            feedHeld = -1
        ELSE
            feedHeld = 0
        END IF
    LOOP
    ' Continuous feeding is time-based, not one spawn per mouse event/frame.
    IF feedHeld AND infoOpen = 0 THEN
        feedClock = feedClock - dt
        IF feedClock <= 0 THEN
            feedClock = feedClock + FOOD_INTERVAL
            FoodSpawn feedX
            FoodSpawn feedX
        END IF
    END IF
    ' A held stationary brush also removes any freshly grown algae beneath it.
    IF cleanHeld AND algaeGrew THEN
        CleanGlass algaeLayer, cleanLastX, cleanLastY, cleanLastX, cleanLastY
        cleanDirty = -1
    END IF
    ' Recompute occupied bounds once per completed stroke, keeping future
    ' alpha blits small even after the player cleans a whole colony.
    IF cleanHeld = 0 AND cleanDirty THEN
        FOR ag = 1 TO ALGAE_N
            RefreshGlassBounds algaeLayer, algaeMinX(ag), algaeMinY(ag), algaeMaxX(ag), algaeMaxY(ag)
        NEXT
        cleanDirty = 0: glassChanged = -1
    END IF
    ' Rebuild the union only on growth or after a cleaning stroke.
    IF glassChanged THEN
        BuildGlassRegions algaeMinX(), algaeMinY(), algaeMaxX(), algaeMaxY(), glassX1(), glassY1(), glassX2(), glassY2(), glassCount
    END IF
    ' One shrimp: arc-length motion over the deck polyline.
    ' state 0 = walking, 1 = inspecting the wreck, 2 = short swimming hop.
    IF wreck <> 0 THEN
        shrimpClock = shrimpClock - dt
        shrimpJumpY = 0
        SELECT CASE shrimpState
            CASE 0
                shrimpDist = shrimpDist + shrimpDir * shrimpSpeed * dt
                shrimpAnim = shrimpAnim + 11 * dt
                IF shrimpClock <= 0 THEN
                    IF RND < .45 AND shrimpDist > 28 AND shrimpDist < shrimpTotal - 28 THEN
                        shrimpState = 2
                        shrimpHopAge = 0
                        ' Triple the original height and nominal travel, with a rapid
                        ' lift-off and a long, low-gravity descent onto the deck.
                        shrimpRiseDur = .38 + .12 * RND
                        shrimpFallDur = 1.2 + .55 * RND
                        shrimpHopDur = shrimpRiseDur + shrimpFallDur
                        shrimpHopHeight = 24 + 30 * RND
                        shrimpHopSpan = 3 * shrimpSpeed * 1.9 * (.42 + .15 * RND)
                        shrimpHopStart = shrimpDist
                        shrimpHopEnd = shrimpDist + shrimpDir * shrimpHopSpan
                        IF shrimpHopEnd < 0 THEN shrimpHopEnd = 0
                        IF shrimpHopEnd > shrimpTotal THEN shrimpHopEnd = shrimpTotal
                    ELSE
                        shrimpState = 1
                        shrimpClock = .65 + 1.8 * RND
                    END IF
                END IF
            CASE 1
                ' Small antenna and foreleg movements while picking at the hull.
                shrimpAnim = shrimpAnim + 3 * dt
                IF shrimpClock <= 0 THEN
                    IF RND < .18 THEN shrimpDir = -shrimpDir
                    shrimpState = 0
                    shrimpClock = 2 + 5 * RND
                    shrimpSpeed = 18 + 10 * RND
                END IF
            CASE 2
                shrimpHopAge = shrimpHopAge + dt
                IF shrimpHopAge >= shrimpHopDur THEN
                    shrimpDist = shrimpHopEnd
                    shrimpState = 0
                    shrimpClock = 2 + 4 * RND
                ELSE
                    shrimpHopQ = shrimpHopAge / shrimpHopDur
                    shrimpDist = shrimpHopStart + (shrimpHopEnd - shrimpHopStart) * shrimpHopQ
                    IF shrimpHopAge < shrimpRiseDur THEN
                        shrimpHopQ = shrimpHopAge / shrimpRiseDur
                        shrimpJumpY = shrimpHopHeight * (1 - (1 - shrimpHopQ) ^ 2)
                    ELSE
                        shrimpHopQ = (shrimpHopAge - shrimpRiseDur) / shrimpFallDur
                        shrimpJumpY = shrimpHopHeight * (1 - shrimpHopQ ^ 2)
                    END IF
                END IF
        END SELECT
        ' Turn back at the safe endpoints. A hop never leaves the wreck path.
        IF shrimpDist < 0 THEN
            shrimpDist = 0: shrimpDir = 1
            shrimpState = 1: shrimpClock = .6 + RND: shrimpJumpY = 0
        ELSEIF shrimpDist > shrimpTotal THEN
            shrimpDist = shrimpTotal: shrimpDir = -1
            shrimpState = 1: shrimpClock = .6 + RND: shrimpJumpY = 0
        END IF
        ' Prevent an endpoint pause from selecting the outward direction.
        IF shrimpDist = 0 THEN shrimpDir = 1
        IF shrimpDist = shrimpTotal THEN shrimpDir = -1
        shrimpSeg = 1
        FOR shrimpNode = 2 TO SHR_NODES - 1
            IF shrimpDist > shrimpPathDist(shrimpNode) THEN shrimpSeg = shrimpNode
        NEXT
        shrimpFrac = (shrimpDist - shrimpPathDist(shrimpSeg)) / (shrimpPathDist(shrimpSeg + 1) - shrimpPathDist(shrimpSeg))
        shrimpX = shrimpPathX(shrimpSeg) + shrimpFrac * (shrimpPathX(shrimpSeg + 1) - shrimpPathX(shrimpSeg))
        shrimpY = shrimpPathY(shrimpSeg) + shrimpFrac * (shrimpPathY(shrimpSeg + 1) - shrimpPathY(shrimpSeg)) - shrimpJumpY
        shrimpSlope = 0
        IF shrimpSeg >= 3 THEN shrimpSlope = 1
        shrimpFace = 0
        IF shrimpDir < 0 THEN shrimpFace = 1
        IF shrimpAnim >= SHR_FRAMES THEN shrimpAnim = shrimpAnim - SHR_FRAMES
        shrimpFrame = INT(shrimpAnim)
        IF shrimpState = 2 THEN shrimpFrame = SHR_JUMP
    END IF
    _DONTBLEND
    _PUTIMAGE (0, 0), bg
    _BLEND
    elapsed = elapsed + dt
    ' Hornwort: eight cached poses, played 0..7..0. No geometry per frame.
    hwFrame = INT(elapsed / HW_FRAME_TIME) MOD (2 * HW_FRAMES - 2)
    IF hwFrame >= HW_FRAMES THEN hwFrame = 2 * HW_FRAMES - 2 - hwFrame
    hwLeftFrame = (INT(elapsed / HW_FRAME_TIME) + 3) MOD (2 * HW_FRAMES - 2)
    IF hwLeftFrame >= HW_FRAMES THEN hwLeftFrame = 2 * HW_FRAMES - 2 - hwLeftFrame
    _PUTIMAGE (HW_X + hwCropX(hwFrame), HW_ROOT_Y - HW_H + 1 + hwCropY(hwFrame)), hwCache(hwFrame)
    FOR i = 1 TO NB
        by(i) = by(i) - bs(i) * dt
        IF by(i) < -10 THEN
            by(i) = 675: bx(i) = 1215 + RND * 26 - 13
            bubbleKind(i) = INT(RND * BUBBLE_TYPES)
            br(i) = 1.5 + 6 * bubbleKind(i) / (BUBBLE_TYPES - 1)
            bs(i) = 25 + br(i) * 5 + RND * 12
        END IF
        x = bx(i) + (2 + (675 - by(i)) * .025) * SIN(t * 1.2 + i)
        _PUTIMAGE (x - 10 + bubbleCropX(bubbleKind(i)), by(i) - 10 + bubbleCropY(bubbleKind(i))), bubbleCache(bubbleKind(i))
    NEXT
    FOR gi = 1 TO GUPPY_N
        IF guppyDepth(gi) = 1 AND NOT (playerMode = 3 AND gi = selectedGuppy) THEN
            _PUTIMAGE (guppyX(gi) - guppyW(gi) / 2 + guppyCropX(gi, guppyFrame(gi)), guppyY(gi) - guppyH(gi) / 2 + guppyCropY(gi, guppyFrame(gi))), guppySprite(gi, guppyFrame(gi))
        END IF
    NEXT
    FOR ai = 1 TO ANGEL_N
        IF angelDepth(ai) = 1 AND NOT (playerMode = 4 AND ai = selectedAngel) THEN
            _PUTIMAGE (angelX(ai) - angelW(ai) / 2 + angelCropX(ai, angelFrame(ai)), angelY(ai) - angelH(ai) / 2 + angelCropY(ai, angelFrame(ai))), angelSprite(ai, angelFrame(ai))
        END IF
    NEXT
    ' School stays behind the wreck. The controlled leader is drawn in front.
    FOR fi = 1 TO FISH_N
        IF NOT (playerMode = 2 AND fi = 1) THEN
            _PUTIMAGE (fishX(fi) - neonW(fi) / 2 + neonCropX(fi, fishFrame(fi)), fishY(fi) - neonH(fi) / 2 + neonCropY(fi, fishFrame(fi))), individualSprite(fi, fishFrame(fi))
        END IF
    NEXT
    IF wreck <> 0 THEN _PUTIMAGE (wreckX + wreckCropX, wreckY + wreckCropY), wreck
    ' On the wreck, under foreground plants, fish and algae.
    IF wreck <> 0 THEN
        _PUTIMAGE (shrimpX - SHR_W / 2 + shrimpCropX(shrimpSlope, shrimpFace, shrimpFrame), shrimpY - SHR_H / 2 + shrimpCropY(shrimpSlope, shrimpFace, shrimpFrame)), shrimpCache(shrimpSlope, shrimpFace, shrimpFrame)
    END IF
    FOR i = 1 TO clusters
        anim = (elapsed * .85 + cp(i)) / (2 * PI)
        f = INT((anim - INT(anim)) * NF)
        _PUTIMAGE (cx(i) - GRASS_ORIGIN_X + grassCropX(i, f), GRASS_TOP + grassCropY(i, f)), cache(i, f)
    NEXT
    ' Third hornwort: behind the bushes, but in front of the tall grass.
    _PUTIMAGE (HW_LEFT_X + hwLeftCropX(hwLeftFrame), HW_LEFT_ROOT_Y - HW_LEFT_H + 1 + hwLeftCropY(hwLeftFrame)), hwLeftCache(hwLeftFrame)
    FOR bi = 1 TO bushCount
        anim = (elapsed * .85 + bushPhase(bi)) / (2 * PI)
        f = INT((anim - INT(anim)) * NF)
        _PUTIMAGE (bushX(bi) - BW / 2 + bushCropX(bi, f), bushY(bi) - BH + 5 + bushCropY(bi, f)), bushCache(bi, f)
    NEXT
    FOR gi = 1 TO GUPPY_N
        IF guppyDepth(gi) = 0 AND NOT (playerMode = 3 AND gi = selectedGuppy) THEN
            _PUTIMAGE (guppyX(gi) - guppyW(gi) / 2 + guppyCropX(gi, guppyFrame(gi)), guppyY(gi) - guppyH(gi) / 2 + guppyCropY(gi, guppyFrame(gi))), guppySprite(gi, guppyFrame(gi))
        END IF
    NEXT
    FOR ai = 1 TO ANGEL_N
        IF angelDepth(ai) = 0 AND NOT (playerMode = 4 AND ai = selectedAngel) THEN
            _PUTIMAGE (angelX(ai) - angelW(ai) / 2 + angelCropX(ai, angelFrame(ai)), angelY(ai) - angelH(ai) / 2 + angelCropY(ai, angelFrame(ai))), angelSprite(ai, angelFrame(ai))
        END IF
    NEXT
    IF playerMode = 2 THEN
        _PUTIMAGE (fishX(1) - neonW(1) / 2 + neonCropX(1, fishFrame(1)), fishY(1) - neonH(1) / 2 + neonCropY(1, fishFrame(1))), individualSprite(1, fishFrame(1))
    ELSEIF playerMode = 3 THEN
        gi = selectedGuppy
        _PUTIMAGE (guppyX(gi) - guppyW(gi) / 2 + guppyCropX(gi, guppyFrame(gi)), guppyY(gi) - guppyH(gi) / 2 + guppyCropY(gi, guppyFrame(gi))), guppySprite(gi, guppyFrame(gi))
    ELSEIF playerMode = 4 THEN
        ai = selectedAngel
        _PUTIMAGE (angelX(ai) - angelW(ai) / 2 + angelCropX(ai, angelFrame(ai)), angelY(ai) - angelH(ai) / 2 + angelCropY(ai, angelFrame(ai))), angelSprite(ai, angelFrame(ai))
    END IF
    _PUTIMAGE (catX - CAT_W / 2 + catCropX(catFrame), catY - CAT_H / 2 + catCropY(catFrame)), catSprite(catFrame)
    FOR di = 1 TO DUST_N
        IF dustLife(di) > 0 THEN
            da = INT(7 * dustLife(di) / dustMax(di))
            IF da > 0 THEN
                dk = dustKind(di): ds = dustSize(di)
                _PUTIMAGE (dustX(di) - 14 + dustCropX(dk, ds, da), dustY(di) - 14 + dustCropY(dk, ds, da)), dustCache(dk, ds, da)
            END IF
        END IF
    NEXT
    IF foodCount > 0 THEN
        FOR foodSlot = 1 TO foodHigh
            IF foodLive(foodSlot) THEN
                x = INT(foodX(foodSlot)) - foodSize(foodSlot) \ 2
                y = INT(foodY(foodSlot)) - foodSize(foodSlot) \ 2
                LINE (x, y)-(x + foodSize(foodSlot) - 1, y + foodSize(foodSlot) - 1), foodPaint(foodTint(foodSlot)), BF
            END IF
        NEXT
    END IF
    FOR si = 1 TO snailCount
        SELECT CASE snailState(si)
            CASE 0: sf = INT(snailAge(si) * 8) MOD 8
            CASE 1: sf = 8 + INT(snailAge(si) * 10): IF sf > 15 THEN sf = 15
            CASE 2: sf = 16 + INT(snailAge(si) * 3) MOD 8
            CASE 3: sf = 15
        END SELECT
        _PUTIMAGE (snailX(si) - SNAIL_W / 2 + snailCropX(si - 1, sf), snailY(si) - SNAIL_H / 2 + snailCropY(si - 1, sf)), snailCache(si - 1, sf)
    NEXT
    ' Frontmost layer, even in front of the controlled fish and glass snails.
    ' Draw the exact union of occupied rectangles once per pixel, even if
    ' multiple 200 px colonies overlap. No double alpha compositing.
    FOR ag = 1 TO glassCount
        _PUTIMAGE (glassX1(ag), glassY1(ag))-(glassX2(ag), glassY2(ag)), algaeLayer, 0, (glassX1(ag), glassY1(ag))-(glassX2(ag), glassY2(ag))
    NEXT
    frames = frames + 1
    IF t < stamp THEN stamp = t: frames = 0
    IF t - stamp >= 1 THEN fps = INT(frames / (t - stamp) + .5): frames = 0: stamp = t
    LINE (0, SH - STATUS_H)-(SW - 1, SH - 1), _RGBA32(0, 0, 128, 179), BF
    COLOR _RGB32(255, 255, 255)
    _PRINTMODE _KEEPBACKGROUND
    SELECT CASE playerMode
        CASE 0: modeText = "OBSERVER"
        CASE 1: modeText = "CORY | SPACE: tail"
        CASE 2: modeText = "NEON LEADER"
        CASE 3: modeText = UCASE$(guppyLabel(selectedGuppy)) + " GUPPY"
        CASE 4: modeText = "ANGELFISH " + LTRIM$(STR$(selectedAngel))
    END SELECT
    _PRINTSTRING (8, SH - STATUS_H + 4), modeText + " | 0:Obs 1:Cory 2:Neon 3:Guppy 4:Angel | LMB - clean | RMB - feed | B: Bckgnd | I: info | M [/]: Mute, +/- 5% " + audioText + " |"
    s = "FPS: " + LTRIM$(STR$(fps))
    _PRINTSTRING (SW - _PRINTWIDTH(s) - 8, SH - STATUS_H + 4), s
    IF infoOpen AND infoPanel <> 0 THEN _PUTIMAGE ((SW - 900) / 2, (SH - STATUS_H - 342) / 2), infoPanel
    _DISPLAY
LOOP UNTIL exitGame
IF musicHandle > 0 THEN
    _SNDSTOP musicHandle
    _SNDCLOSE musicHandle
END IF
IF bubbleSoundHandle > 0 THEN
    _SNDSTOP bubbleSoundHandle
    _SNDCLOSE bubbleSoundHandle
END IF
FOR i = 1 TO clusters
    FOR f = 0 TO NF - 1
        _FREEIMAGE cache(i, f)
    NEXT
NEXT
FOR bi = 1 TO bushCount
    FOR f = 0 TO NF - 1
        _FREEIMAGE bushCache(bi, f)
    NEXT
NEXT
FOR k = 0 TO BUBBLE_TYPES - 1
    _FREEIMAGE bubbleCache(k)
NEXT
FOR hwFrame = 0 TO HW_FRAMES - 1
    _FREEIMAGE hwCache(hwFrame)
    _FREEIMAGE hwLeftCache(hwFrame)
NEXT
IF wreck <> 0 THEN
    FOR shrimpSlope = 0 TO 1
        FOR shrimpFace = 0 TO 1
            FOR shrimpBuildFrame = 0 TO SHR_JUMP
                _FREEIMAGE shrimpCache(shrimpSlope, shrimpFace, shrimpBuildFrame)
            NEXT
        NEXT
    NEXT
END IF
IF wreck <> 0 THEN _FREEIMAGE wreck
FOR fishIndex = 1 TO FISH_N
    FOR fi = 0 TO 19
        _FREEIMAGE individualSprite(fishIndex, fi)
    NEXT
NEXT
FOR fi = 0 TO 63
    _FREEIMAGE catSprite(fi)
NEXT
FOR dk = 0 TO 3
    FOR ds = 2 TO 6
        FOR da = 0 TO 7
            _FREEIMAGE dustCache(dk, ds, da)
        NEXT
    NEXT
NEXT
FOR sk = 0 TO snailCount - 1
    FOR sf = 0 TO 23
        _FREEIMAGE snailCache(sk, sf)
    NEXT
NEXT
FOR gi = 1 TO GUPPY_N
    FOR gf = 0 TO GUPPY_FRAMES - 1
        _FREEIMAGE guppySprite(gi, gf)
    NEXT
NEXT
FOR ai = 1 TO ANGEL_N
    FOR af = 0 TO ANGEL_FRAMES - 1
        _FREEIMAGE angelSprite(ai, af)
    NEXT
NEXT
IF infoPanel <> 0 THEN _FREEIMAGE infoPanel
_FREEIMAGE algaeLayer
FOR wallIndex = 1 TO WALL_N
    _FREEIMAGE bgCache(wallIndex)
NEXT
SYSTEM

' TEN MEGA PRODUCTIONS - INFO: 3 original 64x64 ARGB RLE portraits from LEOS_INFO.bi
LeosInfoData:
DATA 1981,1,4279570463,26,4279174416,3,4278255624,2,4279174416,4,4278255624,1,4279174416,1,4279570463
DATA 24,4279174416,1,4278255624,1,4280491568,1,4279174416,1,4279570463,21,4280491568,3,4278255624,1
DATA 4279174416,3,4280491568,2,4279570463,1,4280491568,3,4281933892,1,4279570463,4,4278255624,21,4280491568
DATA 1,4279174416,3,4279570463,19,4282070108,1,4281933892,1,4280491568,1,4281933892,1,4280491568,1
DATA 4279570463,1,4281933892,3,4290542181,2,4281933892,1,4287963173,2,4290542181,1,4294093953,1,4289288031
DATA 1,4280491568,2,4281933892,1,4280491568,1,4279570463,1,4281933892,19,4282070108,4,4279570463,17
DATA 4282070108,1,4280491568,2,4278255624,1,4279570463,2,4289288031,2,4287963173,3,4289288031,1,4281933892
DATA 1,4280491568,1,4279570463,2,4279174416,1,4287963173,2,4290542181,2,4294093953,1,4290542181,1
DATA 4280491568,1,4279174416,1,4280491568,18,4282070108,4,4279570463,16,4282070108,1,4280491568,1,4279174416
DATA 1,4280491568,1,4279570463,2,4287963173,1,4289288031,1,4290542181,1,4289288031,1,4281933892,1
DATA 4280491568,1,4279174416,1,4280491568,3,4287963173,2,4281933892,1,4287963173,1,4290542181,1,4289288031
DATA 1,4281933892,1,4289288031,1,4294093953,1,4289288031,1,4278255624,1,4279570463,17,4282070108,4
DATA 4279570463,15,4282070108,1,4279570463,1,4278255624,1,4281933892,1,4289288031,2,4287963173,2,4289288031
DATA 1,4280491568,1,4279570463,1,4287963173,3,4289288031,1,4290542181,1,4289288031,1,4290542181,1
DATA 4294093953,1,4290542181,1,4287963173,1,4281933892,1,4290542181,1,4289288031,1,4279570463,1,4289288031
DATA 1,4294093953,1,4287963173,2,4279570463,16,4282070108,4,4279570463,14,4282070108,3,4279570463,2
DATA 4287963173,1,4289288031,1,4290542181,1,4287963173,1,4280491568,1,4279570463,1,4287963173,1,4289288031
DATA 1,4290542181,1,4294093953,1,4290542181,1,4289288031,1,4290542181,1,4294093953,1,4289288031,1
DATA 4279570463,1,4280491568,1,4279570463,1,4281933892,1,4294093953,1,4289288031,1,4287963173,1,4290542181
DATA 1,4294093953,1,4289288031,1,4279174416,1,4279570463,15,4282070108,4,4279570463,14,4282070108,1
DATA 4279174416,1,4289288031,2,4287963173,2,4289288031,1,4280491568,1,4279570463,1,4281933892,2,4290542181
DATA 1,4294093953,1,4289288031,1,4279570463,1,4280491568,2,4290542181,1,4281933892,1,4279570463,4
DATA 4287963173,1,4280491568,3,4287963173,1,4290542181,1,4294093953,1,4289288031,1,4278255624,1,4279570463
DATA 14,4282070108,4,4279570463,2,4282070108,1,4284172148,1,4283641438,9,4282070108,1,4279174416,1
DATA 4278255624,1,4289288031,3,4287963173,1,4280491568,1,4279570463,1,4287963173,1,4289288031,2,4287963173
DATA 1,4281933892,2,4280491568,1,4287963173,1,4280491568,1,4279570463,1,4287963173,2,4290542181,1
DATA 4294093953,2,4290542181,2,4287963173,1,4294093953,2,4281933892,1,4290542181,1,4294093953,1,4290542181
DATA 1,4280491568,1,4279570463,12,4282070108,1,4284172148,4,4279570463,3,4284172148,1,4282070108,1
DATA 4283641438,1,4284172148,6,4282070108,1,4279570463,1,4280491568,2,4289288031,2,4287963173,1,4279570463
DATA 1,4280491568,1,4289288031,1,4287963173,1,4280491568,1,4279570463,1,4279174416,1,4279570463,3
DATA 4287963173,1,4289288031,2,4290542181,6,4294093953,3,4290542181,1,4287963173,1,4280491568,1,4289288031
DATA 1,4294093953,1,4290542181,1,4279174416,1,4280491568,10,4282070108,2,4284172148,4,4279570463,2
DATA 4284172148,2,4282070108,2,4284172148,5,4282070108,1,4281933892,1,4278255624,1,4287963173,1,4290542181
DATA 1,4281933892,1,4287963173,1,4281933892,1,4279570463,2,4287963173,1,4279570463,1,4280491568,2
DATA 4287963173,1,4289288031,3,4290542181,12,4294093953,1,4290542181,1,4287963173,1,4279570463,1,4290542181
DATA 1,4294093953,1,4289288031,1,4279570463,7,4282070108,1,4284172148,1,4282070108,1,4283641438,1
DATA 4284172148,1,4282070108,4,4279570463,1,4284172148,2,4282070108,2,4284172148,6,4282070108,1,4281933892
DATA 1,4278255624,1,4287963173,1,4290542181,1,4280491568,1,4287963173,4,4280491568,2,4287963173,4
DATA 4290542181,15,4294093953,1,4290542181,1,4287963173,1,4281933892,1,4294093953,1,4290542181,1,4279174416
DATA 7,4282070108,2,4284172148,3,4282070108,2,4279570463,1,4280491568,1,4279570463,5,4284172148,6
DATA 4282070108,1,4281933892,1,4279570463,1,4289288031,2,4287963173,1,4281933892,1,4280491568,2,4287963173
DATA 2,4289288031,4,4290542181,17,4294093953,1,4290542181,2,4287963173,1,4294093953,1,4289288031,1
DATA 4279570463,5,4282070108,2,4284172148,3,4282070108,1,4284172148,2,4279570463,1,4280491568,1,4279570463
DATA 3,4284172148,1,4283641438,1,4282070108,1,4284172148,4,4282070108,1,4281933892,1,4279570463,2
DATA 4289288031,1,4281933892,1,4287963173,1,4280491568,1,4287963173,3,4289288031,5,4290542181,13,4294093953
DATA 2,4293318097,3,4294093953,1,4289288031,1,4281933892,1,4294093953,1,4290542181,1,4278255624,5
DATA 4282070108,1,4284172148,3,4282070108,2,4284172148,2,4279570463,1,4280491568,1,4279570463,2,4284172148
DATA 1,4282070108,2,4283641438,2,4282070108,2,4284172148,1,4282070108,2,4280491568,1,4290542181,4
DATA 4287963173,3,4289288031,6,4290542181,19,4294093953,2,4289288031,1,4294093953,1,4281933892,1,4279570463
DATA 7,4282070108,3,4284172148,2,4279570463,1,4280491568,1,4279570463,2,4284172148,1,4283641438,2
DATA 4284172148,1,4282070108,2,4284172148,1,4283641438,1,4282070108,1,4281933892,1,4280491568,1,4289288031
DATA 1,4287963173,1,4289288031,2,4287963173,3,4289288031,6,4290542181,18,4294093953,3,4290542181,1
DATA 4294093953,1,4290542181,1,4278255624,2,4282070108,1,4283641438,3,4282070108,4,4284172148,2,4279570463
DATA 1,4280491568,1,4279570463,1,4284172148,1,4282070108,3,4284172148,1,4282070108,2,4284172148,1
DATA 4283641438,1,4282070108,1,4281933892,1,4278255624,1,4281933892,1,4290542181,3,4287963173,1,4290542181
DATA 3,4289288031,6,4290542181,12,4294093953,2,4293318097,3,4294093953,1,4290542181,1,4287963173,2
DATA 4294093953,1,4289288031,1,4279174416,1,4282070108,2,4284172148,2,4282070108,3,4284172148,1,4282070108
DATA 1,4284172148,2,4279570463,1,4280491568,1,4279570463,3,4284172148,1,4283641438,1,4282070108,3
DATA 4284172148,1,4282070108,1,4284172148,1,4282070108,1,4280491568,2,4289288031,1,4287963173,1,4281933892
DATA 1,4289288031,1,4290542181,3,4289288031,5,4290542181,19,4294093953,1,4290542181,1,4287963173,1
DATA 4294093953,1,4289288031,1,4278255624,3,4284172148,1,4282070108,2,4284172148,2,4282070108,2,4284172148
DATA 2,4279570463,1,4280491568,1,4279570463,3,4284172148,1,4282070108,6,4284172148,1,4282070108,1
DATA 4280491568,1,4290542181,4,4287963173,4,4289288031,2,4290542181,10,4294093953,1,4290542181,5,4294093953
DATA 2,4290542181,4,4294093953,1,4290542181,1,4287963173,1,4294093953,1,4290542181,1,4279174416,2
DATA 4284172148,1,4282070108,2,4284172148,2,4282070108,3,4284172148,2,4279570463,1,4280491568,1,4279570463
DATA 10,4284172148,1,4282070108,1,4279174416,1,4281933892,1,4289288031,3,4287963173,3,4289288031,1
DATA 4290542181,1,4294093953,5,4290542181,3,4294093953,1,4290542181,2,4294093953,1,4290542181,1,4294093953
DATA 1,4290542181,4,4287963173,1,4290542181,1,4289288031,1,4290542181,3,4294093953,1,4289288031,2
DATA 4290542181,1,4279570463,1,4284172148,1,4283641438,8,4284172148,2,4279570463,1,4280491568,1,4279570463
DATA 10,4284172148,1,4283641438,1,4279174416,1,4279570463,1,4289288031,1,4287963173,1,4281933892,1
DATA 4287963173,1,4290542181,1,4289288031,2,4290542181,2,4289288031,5,4287963173,1,4289288031,1,4290542181
DATA 1,4289288031,3,4294093953,1,4290542181,1,4289288031,1,4280491568,2,4287963173,1,4290542181,1
DATA 4294093953,5,4290542181,1,4287963173,2,4290542181,1,4279174416,10,4284172148,2,4279570463,1,4280491568
DATA 1,4279570463,11,4284172148,1,4281933892,1,4279174416,2,4287963173,1,4281933892,1,4289288031,2
DATA 4290542181,1,4289288031,1,4281933892,1,4279174416,1,4281933892,2,4287963173,1,4281933892,1,4279570463
DATA 1,4278255624,1,4279174416,1,4281933892,1,4287963173,1,4290542181,2,4294093953,1,4289288031,3
DATA 4280491568,1,4281933892,1,4280491568,2,4281933892,2,4280491568,1,4281933892,2,4279570463,1,4289288031
DATA 1,4281933892,1,4280491568,10,4284172148,4,4279570463,11,4284172148,1,4282070108,1,4278255624,1
DATA 4280491568,1,4281933892,1,4287963173,1,4289288031,1,4281933892,1,4279570463,1,4281933892,1,4280491568
DATA 1,4287963173,1,4289288031,2,4290542181,3,4289288031,1,4287963173,1,4279570463,4,4279174416,1
DATA 4279570463,1,4287963173,1,4289288031,2,4287963173,1,4281933892,1,4287963173,4,4294093953,1,4289963178
DATA 1,4279570463,1,4281933892,1,4279570463,11,4284172148,2,4279570463,1,4280491568,1,4279570463,12
DATA 4284172148,1,4281933892,1,4279174416,1,4287963173,1,4280491568,1,4281933892,1,4278255624,1,4281933892
DATA 1,4290542181,1,4289288031,2,4290542181,1,4287963173,2,4281933892,1,4280491568,3,4287963173,1
DATA 4279174416,1,4281933892,1,4290542181,1,4289288031,1,4283641438,1,4290542181,1,4287963173,1,4280491568
DATA 1,4278255624,1,4279570463,1,4283641438,1,4280491568,1,4287963173,1,4294093953,1,4287963173,1
DATA 4289963178,1,4281933892,1,4279570463,2,4279174416,1,4280491568,9,4284172148,2,4279570463,1,4280491568
DATA 1,4279570463,11,4284172148,1,4283641438,1,4279174416,1,4278255624,2,4279570463,1,4281933892,1
DATA 4279570463,1,4289963178,1,4290542181,1,4289288031,1,4287963173,1,4279174416,1,4284899192,1,4279174416
DATA 1,4278255624,1,4282070108,1,4283641438,1,4281933892,1,4289288031,1,4280491568,1,4289288031,2
DATA 4294093953,1,4281933892,1,4294093953,1,4287963173,1,4290542181,1,4281933892,1,4280491568,1,4289963178
DATA 1,4290542181,1,4289288031,1,4290542181,1,4287963173,1,4289963178,1,4284899192,1,4279570463,1
DATA 4283641438,1,4290542181,1,4289288031,1,4280491568,8,4284172148,2,4279570463,1,4280491568,1,4279570463
DATA 10,4284172148,1,4282070108,1,4280491568,1,4290542181,1,4289288031,1,4279174416,1,4278255624,2
DATA 4287963173,1,4284899192,1,4290542181,2,4287963173,1,4289288031,1,4294093953,1,4284899192,1,4280491568
DATA 1,4289288031,1,4290542181,2,4289288031,1,4280491568,1,4290542181,2,4294093953,1,4283641438,2
DATA 4294093953,1,4290542181,6,4294093953,1,4290542181,1,4289963178,1,4284899192,1,4290542181,2,4294093953
DATA 1,4290542181,1,4280491568,1,4281933892,7,4284172148,2,4279570463,1,4280491568,1,4279570463,9
DATA 4284172148,1,4282070108,1,4280491568,1,4290542181,1,4294093953,2,4290542181,1,4281933892,2,4287963173
DATA 2,4290542181,1,4289288031,1,4290542181,4,4294093953,3,4290542181,1,4284899192,1,4287963173,1
DATA 4290542181,2,4294093953,1,4290542181,1,4283641438,10,4294093953,1,4287963173,1,4294093953,1,4290542181
DATA 1,4289288031,2,4290542181,1,4279174416,7,4284172148,2,4279570463,1,4280491568,1,4279570463,9
DATA 4284172148,2,4281933892,1,4290542181,2,4287963173,1,4290542181,1,4289288031,1,4287963173,1,4289288031
DATA 1,4290542181,1,4293318097,3,4294093953,4,4290542181,2,4294093953,2,4289288031,1,4290542181,12
DATA 4294093953,1,4293318097,1,4294093953,3,4290542181,1,4294093953,1,4290542181,1,4289288031,1,4279570463
DATA 6,4284172148,1,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,3,4284172148,1
DATA 4284899192,5,4284172148,2,4281933892,1,4290542181,1,4287963173,1,4289288031,1,4287963173,1,4290542181
DATA 1,4287963173,1,4289288031,2,4290542181,8,4294093953,1,4290542181,1,4289288031,2,4290542181,14
DATA 4294093953,1,4287963173,1,4289288031,2,4294093953,1,4290542181,1,4289288031,1,4279174416,4,4284172148
DATA 2,4284899192,1,4284172148,2,4279570463,1,4280491568,1,4279570463,2,4284172148,2,4284899192,2
DATA 4284172148,1,4284899192,2,4284172148,1,4281933892,1,4280491568,1,4290542181,1,4287963173,2,4290542181
DATA 2,4287963173,1,4289288031,11,4290542181,1,4289288031,1,4290542181,5,4294093953,1,4290542181,9
DATA 4294093953,1,4289288031,1,4287963173,1,4290542181,2,4294093953,1,4289288031,1,4279570463,4,4284172148
DATA 1,4284899192,2,4284172148,2,4279570463,1,4280491568,1,4279570463,2,4284172148,1,4284899192,6
DATA 4284172148,1,4282070108,1,4280491568,2,4289288031,1,4290542181,1,4289288031,1,4279174416,1,4287963173
DATA 4,4290542181,6,4294093953,1,4290542181,1,4287963173,4,4290542181,1,4294093953,1,4294765526,1
DATA 4294093953,2,4290542181,9,4294093953,2,4289288031,1,4294093953,1,4289288031,1,4279570463,5,4284172148
DATA 1,4284899192,1,4284172148,1,4284899192,2,4279570463,1,4280491568,1,4279570463,2,4284899192,2
DATA 4284172148,2,4284899192,1,4284172148,1,4284899192,2,4284172148,2,4281933892,2,4290542181,2,4287963173
DATA 1,4290542181,2,4289288031,3,4290542181,5,4294093953,1,4289288031,1,4287963173,1,4294093953,2
DATA 4287963173,2,4290542181,1,4289288031,1,4290542181,1,4294093953,1,4287963173,1,4290542181,8,4294093953
DATA 1,4287963173,1,4289288031,1,4294093953,1,4289288031,1,4280491568,4,4284172148,3,4284899192,1
DATA 4284172148,2,4279570463,1,4280491568,1,4279570463,1,4284899192,1,4284172148,2,4284899192,2,4284172148
DATA 1,4284899192,3,4284172148,1,4281933892,1,4280491568,2,4290542181,2,4287963173,2,4290542181,1
DATA 4289288031,4,4290542181,3,4294093953,1,4290542181,3,4287963173,1,4279570463,1,4281933892,4,4287963173
DATA 2,4294093953,1,4287963173,1,4290542181,6,4294093953,1,4289288031,2,4290542181,1,4294093953,1
DATA 4289288031,1,4279570463,2,4284899192,1,4284172148,2,4284899192,2,4284172148,1,4284899192,1,4280491568
DATA 1,4279570463,1,4280491568,1,4279570463,1,4284172148,2,4284899192,2,4284172148,3,4284899192,3
DATA 4284172148,1,4279570463,1,4287963173,2,4290542181,1,4289288031,1,4287963173,7,4290542181,1,4294093953
DATA 1,4290542181,1,4289288031,2,4290542181,4,4287963173,1,4290542181,5,4294093953,1,4287963173,1
DATA 4290542181,4,4294093953,2,4290542181,2,4294093953,1,4290542181,1,4279570463,1,4284172148,4,4284899192
DATA 1,4284172148,3,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,2,4284899192,2
DATA 4284172148,4,4284899192,1,4284172148,2,4284899192,1,4282070108,1,4280491568,1,4290542181,1,4287963173
DATA 2,4290542181,1,4287963173,5,4290542181,1,4294093953,1,4290542181,1,4289288031,4,4290542181,1
DATA 4289288031,1,4290542181,1,4294093953,1,4290542181,6,4294093953,1,4287963173,8,4294093953,1,4283641438
DATA 1,4279570463,9,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,2,4284899192,1
DATA 4284172148,8,4284899192,1,4284172148,1,4279174416,1,4287963173,1,4294093953,2,4290542181,2,4289288031
DATA 4,4290542181,1,4294093953,2,4289288031,5,4290542181,2,4294093953,1,4290542181,6,4294093953,1
DATA 4289288031,1,4290542181,3,4294093953,1,4290542181,2,4294093953,1,4290542181,1,4280491568,10,4284899192
DATA 1,4280491568,1,4279570463,1,4280491568,1,4279570463,12,4284899192,1,4284172148,1,4279570463,1
DATA 4281933892,1,4290542181,1,4294093953,1,4289288031,1,4287963173,3,4290542181,1,4294093953,1,4290542181
DATA 1,4287963173,1,4289288031,1,4287963173,1,4289288031,8,4290542181,2,4294093953,1,4289288031,1
DATA 4294093953,2,4290542181,2,4294093953,1,4289288031,1,4279570463,1,4284899192,1,4281933892,1,4279174416
DATA 1,4282070108,10,4284899192,2,4279570463,1,4280491568,1,4279570463,13,4284899192,1,4284172148,3
DATA 4279570463,1,4279174416,1,4279570463,2,4290542181,1,4289288031,1,4290542181,1,4294093953,2,4287963173
DATA 1,4281933892,1,4280491568,7,4287963173,1,4289288031,2,4287963173,1,4283641438,2,4290542181,3
DATA 4294093953,1,4290542181,1,4278255624,2,4279570463,1,4282070108,11,4284899192,1,4280491568,1,4279570463
DATA 1,4280491568,1,4279570463,15,4284899192,2,4281933892,1,4280491568,1,4279174416,4,4290542181,1
DATA 4294093953,1,4290542181,1,4289288031,2,4290542181,1,4289288031,1,4287963173,1,4290542181,13,4294093953
DATA 1,4289288031,1,4279570463,14,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,17
DATA 4284899192,1,4282070108,1,4278255624,1,4281933892,2,4290542181,1,4289288031,1,4290542181,1,4294093953
DATA 6,4290542181,2,4289288031,2,4290542181,9,4294093953,1,4287963173,1,4279570463,14,4284899192,1
DATA 4280491568,1,4279570463,1,4280491568,1,4279570463,17,4284899192,1,4282070108,1,4279174416,1,4287963173
DATA 1,4289288031,2,4290542181,1,4289288031,1,4290542181,1,4294093953,3,4290542181,4,4289288031,2
DATA 4290542181,9,4294093953,1,4287963173,1,4279570463,9,4284899192,1,4289963178,3,4284899192,1,4289963178
DATA 1,4280491568,1,4279570463,1,4280491568,1,4279570463,17,4284899192,1,4282070108,1,4279174416,1
DATA 4290542181,1,4281933892,1,4289288031,3,4290542181,1,4294093953,5,4290542181,2,4289288031,1,4290542181
DATA 10,4294093953,1,4289288031,1,4279174416,9,4284899192,1,4289963178,4,4284899192,1,4280491568,1
DATA 4279570463,1,4280491568,1,4279570463,17,4284899192,1,4282070108,1,4279174416,2,4290542181,1,4281933892
DATA 1,4289288031,1,4290542181,1,4289288031,5,4290542181,11,4294093953,2,4290542181,1,4294093953,1
DATA 4289288031,1,4279174416,5,4284899192,1,4289963178,8,4284899192,1,4280491568,1,4279570463,1,4280491568
DATA 1,4279570463,17,4284899192,1,4282070108,1,4279174416,2,4290542181,1,4289288031,2,4287963173,1
DATA 4289288031,5,4290542181,5,4294093953,1,4293318097,4,4294093953,2,4290542181,2,4294093953,1,4289288031
DATA 1,4279174416,14,4284899192,1,4280491568,1,4279570463,2,4280491568,17,4284899192,1,4283641438,1
DATA 4278255624,3,4290542181,2,4287963173,1,4281933892,1,4287963173,1,4289288031,1,4290542181,1,4294093953
DATA 2,4290542181,8,4294093953,2,4289288031,3,4294093953,1,4290542181,1,4279174416,9,4284899192,1
DATA 4289963178,4,4284899192,1,4280491568,1,4279570463,2,4280491568,17,4284899192,1,4284172148,1,4278255624
DATA 3,4290542181,3,4287963173,2,4281933892,2,4287963173,2,4290542181,2,4294093953,1,4290542181,3
DATA 4294093953,1,4290542181,2,4287963173,4,4294093953,1,4290542181,1,4279174416,2,4289963178,3,4284899192
DATA 1,4289963178,8,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,1,4284899192,1
DATA 4289963178,3,4284899192,1,4289963178,3,4284899192,1,4289963178,7,4284899192,1,4284172148,1,4278255624
DATA 3,4290542181,1,4289288031,4,4287963173,1,4281933892,1,4279570463,9,4287963173,1,4289288031,5
DATA 4294093953,1,4290542181,1,4279174416,1,4284172148,1,4284899192,1,4289963178,10,4284899192,1,4289963178
DATA 1,4280491568,1,4279570463,1,4280491568,1,4279570463,1,4289963178,6,4284899192,1,4289963178,7
DATA 4284899192,1,4289963178,1,4284172148,2,4278255624,4,4290542181,1,4289288031,5,4287963173,1,4281933892
DATA 1,4280491568,1,4279570463,1,4280491568,3,4279570463,1,4287963173,1,4290542181,6,4294093953,1
DATA 4290542181,1,4278255624,2,4279174416,1,4284172148,10,4284899192,1,4289963178,1,4280491568,1,4279570463
DATA 1,4280491568,1,4279570463,6,4284899192,2,4289963178,2,4284899192,1,4289963178,3,4284899192,1
DATA 4289963178,1,4284172148,1,4280491568,1,4282070108,1,4279174416,5,4290542181,1,4289288031,10,4287963173
DATA 1,4289288031,8,4294093953,1,4289288031,1,4278255624,2,4284899192,1,4280491568,1,4289963178,9
DATA 4284899192,1,4289963178,1,4280491568,1,4279570463,1,4280491568,1,4279570463,12,4284899192,2,4289963178
DATA 1,4284899192,1,4279570463,1,4282070108,1,4289963178,1,4278255624,1,4287963173,4,4290542181,2
DATA 4289288031,7,4287963173,2,4289288031,9,4294093953,1,4289288031,1,4278255624,1,4284899192,1,4289963178
DATA 1,4278255624,2,4284172148,8,4284899192,1,4289963178,1,4280491568,1,4279570463,1,4280491568,1
DATA 4279570463,12,4284899192,2,4284172148,1,4279570463,1,4279174416,1,4282070108,1,4281933892,1,4279174416
DATA 1,4279570463,1,4294093953,3,4290542181,2,4289288031,5,4287963173,1,4289288031,2,4290542181,9
DATA 4294093953,1,4290542181,1,4280491568,1,4281933892,1,4289963178,1,4294765526,1,4284899192,1,4278255624
DATA 1,4279570463,1,4284899192,1,4289963178,7,4284899192,1,4280491568,1,4279570463,1,4280491568,1
DATA 4279570463,9,4284899192,1,4289963178,1,4284899192,1,4281933892,2,4278255624,1,4279174416,2,4280491568
DATA 3,4279174416,1,4289288031,5,4290542181,1,4289288031,3,4287963173,1,4289288031,11,4294093953,1
DATA 4290542181,1,4280491568,1,4279570463,1,4284172148,2,4284899192,1,4294765526,1,4284899192,2,4278255624
DATA 1,4281933892,2,4283641438,5,4284899192,1,4280491568,1,4279570463,1,4280491568,1,4279570463,7
DATA 4284899192,1,4289963178,1,4283641438,1,4281933892,1,4280491568,1,4278255624,1,4284899192,1,4280491568
DATA 1,4279570463,1,4280491568,1,4279174416,2,4284899192,1,4278255624,1,4279174416,1,4289288031,4
DATA 4290542181,2,4289288031,2,4287963173,1,4289288031,11,4294093953,1,4281933892,1,4278255624,1,4281933892
DATA 1,4282070108,2,4281933892,1,4284899192,1,4289963178,1,4280491568,1,4289963178,1,4284899192,2
DATA 4278255624,1,4280491568,1,4284899192,1,4289963178,1,4284899192,1,4289963178,1,4280491568,1,4279570463
DATA 1,4280491568,1,4279570463,5,4284899192,1,4289963178,1,4284172148,1,4281933892,1,4279570463,1
DATA 4278255624,1,4280491568,2,4289963178,1,4279174416,2,4279570463,1,4284172148,1,4289963178,1,4281933892
DATA 2,4279570463,1,4279174416,1,4287963173,4,4290542181,2,4289288031,2,4287963173,1,4289288031,9
DATA 4294093953,1,4287963173,1,4278255624,2,4282070108,3,4281933892,1,4279570463,1,4284899192,1,4284172148
DATA 2,4284899192,2,4289963178,1,4278255624,1,4279174416,2,4281933892,1,4284899192,1,4280491568,1
DATA 4279570463,1,4280491568,1,4279570463,2,4284899192,2,4289963178,1,4283641438,1,4281933892,2,4278255624
DATA 2,4279570463,1,4280491568,2,4293318097,1,4282070108,2,4279174416,2,4284899192,1,4278255624,1
DATA 4280491568,1,4279570463,1,4279174416,1,4279570463,1,4287963173,4,4290542181,1,4289288031,3,4287963173
DATA 1,4290542181,7,4294093953,1,4287963173,1,4280491568,1,4284899192,1,4282070108,1,4280491568,1
DATA 4284899192,1,4289963178,2,4280491568,2,4284899192,1,4278255624,1,4280491568,1,4289963178,1,4294765526
DATA 2,4289963178,1,4279174416,1,4278255624,1,4280491568,2,4279570463,2,4280491568,1,4289963178,1
DATA 4284899192,2,4281933892,1,4279174416,1,4278255624,1,4289963178,1,4281933892,1,4279174416,1,4283641438
DATA 1,4290542181,1,4284172148,1,4290542181,1,4284899192,1,4278255624,1,4280491568,1,4279570463,2
DATA 4284899192,1,4279174416,1,4279570463,1,4280491568,1,4279174416,1,4278255624,1,4281933892,1,4289288031
DATA 3,4290542181,1,4287963173,1,4289288031,2,4287963173,1,4289288031,4,4294093953,1,4290542181,1
DATA 4281933892,1,4278255624,1,4289963178,1,4293318097,2,4280491568,1,4284899192,1,4294765526,1,4284172148
DATA 1,4280491568,1,4282070108,1,4280491568,1,4279570463,2,4280491568,3,4284899192,2,4289963178,1
DATA 4284899192,1,4278255624,1,4279570463,1,4280491568,1,4279570463,1,4284172148,1,4281933892,1,4278255624
DATA 2,4279174416,1,4284899192,1,4289963178,1,4280491568,1,4279570463,2,4280491568,1,4278255624,2
DATA 4279570463,1,4278255624,1,4280491568,1,4278255624,1,4284899192,1,4289963178,1,4278255624,1,4280491568
DATA 1,4279570463,1,4284899192,1,4284172148,1,4278255624,1,4280491568,1,4287963173,2,4290542181,2
DATA 4289288031,3,4290542181,3,4294093953,1,4289288031,1,4279174416,1,4279570463,1,4280491568,1,4284899192
DATA 1,4289963178,1,4279570463,2,4281933892,2,4289963178,1,4279570463,1,4281933892,1,4279174416,2
DATA 4280491568,1,4282070108,2,4279174416,1,4279570463,2,4289963178,1,4293318097,1,4280491568,1,4279570463
DATA 1,4281933892,2,4278255624,1,4280491568,1,4284899192,1,4282070108,1,4279570463,1,4284899192,1
DATA 4289963178,1,4279174416,6,4279570463,1,4278255624,1,4279174416,1,4279570463,1,4284899192,1,4284172148
DATA 1,4279174416,2,4278255624,2,4289963178,1,4279174416,1,4278255624,1,4279174416,2,4287963173,1
DATA 4290542181,2,4289288031,4,4294093953,1,4287963173,1,4278255624,1,4279570463,1,4281933892,1,4280491568
DATA 2,4289963178,1,4279570463,1,4281933892,1,4280491568,1,4281933892,1,4289963178,1,4284899192,2
DATA 4279570463,2,4280491568,1,4284899192,1,4289963178,1,4280491568,1,4281933892,1,4280491568,1,4278255624
DATA 1,4281933892,2,4279570463,1,4281933892,1,4278255624,1,4279570463,1,4284899192,1,4294765526,1
DATA 4281933892,1,4279570463,1,4279174416,2,4284899192,1,4280491568,1,4278255624,3,4279570463,1,4280491568
DATA 1,4284899192,1,4280491568,1,4281933892,1,4282070108,1,4279174416,1,4279570463,1,4284899192,1
DATA 4279570463,2,4284899192,1,4278255624,1,4282070108,1,4284899192,1,4278255624,1,4279570463,1,4287963173
DATA 1,4290542181,1,4289288031,1,4290542181,2,4294093953,1,4287963173,1,4278255624,1,4280491568,1
DATA 4283641438,1,4279570463,1,4280491568,1,4293318097,1,4282070108,2,4280491568,1,4281933892,1,4280491568
DATA 1,4282070108,1,4293318097,1,4278255624,4,4280491568,1,4294765526,1,4284899192,1,4281933892,1
DATA 4280491568,1,4284172148,1,4284899192,1,4279570463,1,4279174416,1,4281933892,1,4278255624,2,4280491568
DATA 1,4282070108,1,4284899192,1,4279570463,1,4282070108,1,4284899192,2,4289963178,1,4284899192,3
DATA 4279570463,1,4280491568,1,4290542181,1,4281933892,1,4282070108,1,4284899192,1,4278255624,1,4284172148
DATA 1,4289963178,1,4280491568,1,4278255624,1,4281933892,2,4289963178,1,4284899192,2,4279570463,1
DATA 4279174416,1,4287963173,3,4290542181,1,4287963173,1,4279174416,1,4280491568,1,4281933892,3,4289963178
DATA 1,4284899192,4,4280491568,1,4282070108,1,4284899192,1,4282070108,1,4279570463,1,4280491568,1
DATA 4279570463,1,4280491568,1,4289963178,1,4294765526,1,4293318097,1,4281933892,1,4279570463,1,4284899192
DATA 1,4293318097,1,4282070108,1,4278255624,1,4281933892,1,4278255624,2,4279570463,1,4278255624,1
DATA 4289963178,1,4293318097,1,4289963178,1,4284899192,1,4279570463,1,4282070108,1,4284899192,3,4279570463
DATA 2,4278255624,2,4279174416,2,4289963178,1,4284899192,1,4278255624,3,4279570463,1,4284899192,1
DATA 4289963178,1,4279174416,1,4279570463,2,4280491568,1,4278255624,1,4281933892,1,4287963173,1,4280491568
DATA 1,4279174416,1,4280491568,1,4279570463,1,4284172148,1,4289963178,1,4284899192,1,4293318097,1
DATA 4282070108,1,4279570463,2,4280491568,1,4279570463,1,4284172148,1,4293318097,1,4278255624,1,4279570463
DATA 1,4282070108,2,4289963178,2,4284899192,1,4293318097,1,4279570463,1,4280491568,1,4279570463,1
DATA 4281933892,1,4280491568,1,4279174416,1,4282070108,1,4278255624,2,4280491568,1,4279570463,1,4283641438
DATA 1,4284899192,1,4282070108,1,4278255624,1,4280491568,1,4279570463,1,4279174416,2,4279570463,1
DATA 4281933892,1,4289963178,1,4280491568,3,4279570463,2,4289963178,1,4284899192,2,4279174416,1,4279570463
DATA 1,4278255624,1,4281933892,1,4280491568,2,4279570463,2,4280491568,1,4278255624,1,4279174416,1
DATA 4279570463,2,4280491568,2,4289963178,1,4280491568,1,4278255624,1,4283641438,1,4289963178,1,4284899192
DATA 2,4280491568,1,4282070108,1,4289963178,1,4282070108,1,4279570463,1,4281933892,3,4284899192,1
DATA 4279174416,1,4279570463,2,4289963178,1,4279570463,2,4280491568,2,4279174416,1,4282070108,1,4278255624
DATA 1,4279570463,2,4279174416,3,4278255624,1,4279570463,2,4279174416,1,4279570463,2,4279174416,1
DATA 4280491568,1,4284899192,1,4279570463,1,4279174416,1,4279570463,1,4278255624,1,4279570463,1,4284899192
DATA 1,4284172148,1,4278255624,3,4279174416,2,4278255624,3,4279174416,1,4279570463,1,4279174416,1
DATA 4278255624,1,4279570463,1,4279174416,1,4279570463,1,4284899192,1,4279570463,1,4279174416,1,4279570463
DATA 1,4278255624,1,4284172148,1,4282070108,2,4279174416,1,4280491568,1,4284172148,1,4278255624,1
DATA 4279174416,1,4279570463,1,4280491568,2,4278255624,1,4279570463,1,4279174416,1,4280491568,1,4284899192
DATA 1,4279174416,2,4279570463,1,4279174416,1,4278255624,1,4282070108,1,4278255624,12,4279570463,1
DATA 4279174416,1,4278255624,5,4279570463,2,4278255624,15,4279570463,1,4278255624,4,4279570463,2,4278255624
DATA 2,4279570463,1,4279174416,1,4278255624,2,4279570463,2,4279174416,4,4279570463,1,4279174416,1
DATA 4278255624,5,4279570463,2011,1,4279570463,4,4279174416,52,4279570463,1,4279174416,1,4279570463,3
DATA 4279174416,1,4278255624,1,4280491568,1,4279174416,1,4278255624,2,4279174416,56,4278255624,2,4279174416
DATA 1,4278255624,2,4279570463,2,4279174416,1,4278255624,9,4284899192,41,4289963178,5,4284899192,1
DATA 4284172148,1,4278255624,1,4279174416,1,4278255624,2,4279570463,1,4278255624,1,4283641438,1,4289963178
DATA 2,4293318097,3,4289963178,5,4293318097,12,4294765526,14,4293318097,4,4294765526,1,4293318097,9
DATA 4294765526,1,4293318097,3,4289963178,2,4293318097,1,4289963178,1,4284172148,1,4278255624,2,4279570463
DATA 1,4278255624,1,4282070108,1,4293318097,1,4289963178,12,4284899192,2,4284172148,2,4284899192,2
DATA 4284172148,1,4282070108,1,4279174416,1,4278255624,2,4279570463,1,4280491568,6,4281933892,1,4280491568
DATA 2,4279570463,2,4278255624,2,4282070108,2,4284172148,1,4284899192,9,4284172148,5,4284899192,2
DATA 4293318097,1,4281933892,1,4278255624,1,4280491568,1,4279570463,1,4278255624,1,4284899192,1,4289963178
DATA 2,4284899192,2,4294765526,1,4289963178,1,4284172148,10,4284899192,1,4284172148,1,4280491568,1
DATA 4279570463,1,4280491568,2,4281933892,2,4289963178,1,4293318097,6,4294765526,1,4293318097,2,4289963178
DATA 1,4284899192,1,4281933892,1,4280491568,2,4279570463,1,4282070108,1,4284172148,9,4284899192,1
DATA 4284172148,1,4284899192,2,4294765526,2,4284899192,1,4289963178,1,4284899192,1,4278255624,1,4280491568
DATA 1,4279570463,1,4278255624,1,4284899192,1,4293318097,1,4280491568,4,4289963178,1,4280491568,7
DATA 4284899192,2,4284172148,3,4279570463,1,4282070108,1,4289963178,4,4293318097,12,4294765526,1,4289963178
DATA 1,4284899192,1,4279570463,1,4280491568,1,4278255624,1,4282070108,8,4284899192,1,4280491568,2
DATA 4289963178,1,4284899192,1,4289963178,1,4280491568,1,4289963178,1,4284899192,1,4278255624,1,4280491568
DATA 1,4279570463,1,4278255624,1,4284899192,1,4293318097,1,4280491568,1,4282070108,2,4289963178,1
DATA 4284899192,1,4280491568,7,4284899192,1,4280491568,1,4279570463,1,4279174416,1,4284899192,1,4293318097
DATA 5,4289963178,2,4293318097,6,4294765526,1,4293318097,1,4289963178,3,4293318097,3,4294765526,1
DATA 4289963178,1,4281933892,1,4279570463,1,4280491568,7,4284899192,1,4280491568,1,4282070108,2,4284899192
DATA 1,4284172148,1,4280491568,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1
DATA 4284899192,1,4293318097,1,4282070108,1,4279570463,2,4282070108,1,4280491568,1,4284172148,6,4284899192
DATA 2,4279570463,5,4289963178,1,4293318097,3,4289963178,1,4282070108,1,4279570463,1,4280491568,4
DATA 4279570463,1,4280491568,1,4279570463,1,4281933892,3,4289963178,2,4294765526,1,4293318097,1,4289963178
DATA 1,4293318097,1,4289963178,2,4279570463,6,4284899192,1,4282070108,1,4279570463,2,4282070108,1
DATA 4279570463,1,4282070108,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192
DATA 1,4289963178,1,4284172148,1,4281933892,2,4279570463,1,4282070108,5,4284899192,1,4284172148,1
DATA 4279174416,1,4284899192,7,4289963178,1,4281933892,2,4279570463,10,4278255624,2,4279570463,1,4280491568
DATA 2,4289963178,2,4293318097,2,4289963178,1,4293318097,1,4284899192,1,4279174416,1,4284172148,4
DATA 4284899192,1,4284172148,1,4281933892,2,4279570463,1,4280491568,1,4282070108,1,4289963178,1,4284899192
DATA 1,4278255624,2,4280491568,1,4278255624,1,4284899192,1,4289963178,1,4284899192,1,4284172148,2
DATA 4282070108,5,4284899192,1,4284172148,1,4279570463,6,4289963178,1,4284899192,1,4279570463,4,4278255624
DATA 1,4281933892,1,4287963173,2,4283641438,1,4287963173,1,4283641438,1,4287963173,1,4283641438,1
DATA 4287963173,1,4281933892,4,4278255624,1,4280491568,1,4284899192,6,4289963178,1,4280491568,1,4284172148
DATA 4,4284899192,1,4284172148,2,4282070108,1,4284172148,1,4284899192,1,4289963178,1,4284899192,1
DATA 4278255624,2,4280491568,1,4278255624,1,4284899192,1,4289963178,2,4284899192,2,4282070108,4,4284899192
DATA 1,4282070108,1,4279570463,1,4284899192,1,4293318097,3,4289963178,1,4282070108,1,4279570463,3
DATA 4278255624,1,4279570463,2,4287963173,1,4281933892,8,4279570463,1,4281933892,1,4289288031,1,4283641438
DATA 1,4279570463,3,4278255624,1,4279570463,1,4282070108,3,4289963178,1,4293318097,1,4289963178,1
DATA 4279570463,1,4284172148,4,4284899192,2,4282070108,2,4284899192,1,4289963178,1,4284899192,1,4278255624
DATA 2,4280491568,1,4278255624,1,4284899192,1,4289963178,7,4284899192,1,4282070108,1,4279174416,1
DATA 4284899192,1,4293318097,1,4284899192,2,4289963178,1,4282070108,3,4278255624,1,4280491568,2,4287963173
DATA 2,4280491568,10,4279174416,1,4280491568,1,4279570463,1,4283641438,1,4287963173,1,4280491568,3
DATA 4278255624,1,4282070108,1,4289963178,2,4284899192,1,4293318097,1,4284899192,1,4279174416,1,4284172148
DATA 7,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192,1
DATA 4293318097,6,4284899192,1,4284172148,1,4279570463,1,4284899192,1,4289963178,3,4284899192,1,4280491568
DATA 2,4279174416,1,4278255624,1,4281933892,1,4287963173,1,4279570463,2,4279174416,1,4278255624,1
DATA 4289963178,5,4293318097,1,4289963178,5,4279174416,2,4279570463,1,4281933892,1,4287963173,1,4279570463
DATA 1,4278255624,1,4279174416,1,4280491568,3,4284899192,1,4289963178,1,4284899192,1,4280491568,1
DATA 4284172148,6,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192
DATA 1,4293318097,6,4284899192,1,4279570463,1,4282070108,1,4289963178,3,4284899192,1,4280491568,3
DATA 4278255624,1,4280491568,1,4283641438,1,4279570463,1,4278255624,1,4284899192,2,4289963178,6,4294765526
DATA 1,4293318097,1,4289963178,1,4284899192,6,4279174416,1,4281933892,1,4289288031,1,4280491568,2
DATA 4278255624,1,4280491568,1,4289963178,2,4284899192,1,4289963178,1,4284899192,1,4279570463,6,4284899192
DATA 1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097,6
DATA 4284899192,1,4279570463,1,4284899192,1,4289963178,2,4284899192,1,4280491568,1,4278255624,2,4279174416
DATA 2,4281933892,2,4279174416,1,4279570463,1,4289963178,1,4294765526,1,4293318097,5,4294765526,3
DATA 4293318097,1,4289288031,7,4279174416,1,4280491568,1,4287963173,1,4280491568,1,4278255624,1,4279174416
DATA 1,4280491568,2,4284899192,2,4289963178,1,4280491568,6,4284899192,1,4289963178,1,4284899192,1
DATA 4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097,5,4284899192,1,4279174416,1,4284899192
DATA 1,4289963178,2,4284899192,1,4284172148,1,4278255624,1,4279174416,1,4278255624,2,4283641438,1
DATA 4279174416,1,4278255624,1,4281933892,1,4289963178,4,4293318097,4,4294765526,3,4293318097,1,4289288031
DATA 8,4279174416,1,4281933892,1,4287963173,1,4278255624,1,4279174416,1,4278255624,1,4280491568,2
DATA 4284899192,1,4289963178,1,4284899192,1,4279174416,5,4284899192,1,4289963178,1,4284899192,1,4278255624
DATA 2,4280491568,1,4278255624,1,4284899192,1,4293318097,4,4284899192,1,4280491568,1,4284899192,1
DATA 4289963178,3,4284899192,2,4279174416,1,4278255624,1,4283641438,1,4281933892,2,4279174416,1,4283641438
DATA 3,4289963178,3,4293318097,1,4290542181,7,4287963173,9,4279174416,1,4280491568,1,4287963173,3
DATA 4278255624,3,4284899192,1,4289963178,1,4284172148,1,4280491568,4,4284899192,1,4293318097,1,4284899192
DATA 1,4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097,4,4284899192,1,4279570463,2
DATA 4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279174416,1,4281933892,1,4289288031,1,4281933892
DATA 2,4279174416,1,4284899192,1,4293318097,2,4289963178,3,4289288031,11,4287963173,7,4279174416,2
DATA 4281933892,1,4279174416,1,4278255624,1,4280491568,2,4284899192,1,4289963178,1,4284899192,1,4279570463
DATA 4,4284899192,1,4293318097,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192,1
DATA 4293318097,3,4284899192,1,4281933892,1,4280491568,1,4289963178,2,4284899192,1,4284172148,2,4278255624
DATA 1,4279174416,1,4289288031,1,4281933892,3,4279174416,1,4284899192,1,4293318097,2,4289963178,15
DATA 4287963173,7,4279174416,1,4287963173,1,4279174416,2,4278255624,1,4284172148,2,4284899192,1,4289963178
DATA 1,4279570463,1,4282070108,3,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1
DATA 4278255624,1,4284899192,1,4293318097,3,4284899192,1,4281933892,1,4284899192,1,4289963178,2,4284899192
DATA 1,4279174416,1,4278255624,1,4279174416,1,4283641438,1,4281933892,4,4279174416,1,4281933892,1
DATA 4289288031,18,4287963173,6,4279174416,1,4280491568,1,4281933892,1,4279174416,1,4278255624,1,4279570463
DATA 2,4284899192,1,4289963178,1,4284899192,1,4281933892,3,4284899192,1,4293318097,1,4284899192,1
DATA 4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097,2,4284899192,1,4284172148,1,4278255624
DATA 1,4284899192,1,4289963178,2,4284899192,2,4278255624,1,4280491568,1,4289288031,8,4279174416,4
DATA 4287963173,2,4290542181,12,4287963173,6,4279174416,1,4289288031,1,4279570463,2,4278255624,1,4284172148
DATA 1,4284899192,1,4289963178,1,4284899192,1,4279174416,1,4282070108,2,4284899192,1,4289963178,1
DATA 4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097,2,4284899192,2,4282070108
DATA 1,4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279174416,1,4281933892,1,4287963173,5
DATA 4279174416,5,4287963173,1,4289288031,1,4294093953,1,4290542181,14,4287963173,5,4279174416,1,4281933892
DATA 1,4280491568,1,4279174416,1,4278255624,1,4280491568,2,4284899192,1,4289963178,2,4281933892,2
DATA 4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624,1,4284899192,1,4293318097
DATA 2,4284899192,1,4282070108,1,4284172148,1,4289963178,2,4284899192,1,4279570463,1,4278255624,1
DATA 4280491568,1,4287963173,1,4278255624,4,4279174416,6,4287963173,1,4294093953,1,4290542181,16,4287963173
DATA 5,4279174416,1,4287963173,1,4279570463,1,4278255624,1,4279570463,2,4284899192,1,4289963178,1
DATA 4282070108,1,4281933892,2,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624
DATA 1,4284899192,1,4293318097,2,4284899192,1,4280491568,1,4284172148,1,4289963178,2,4284899192,1
DATA 4279570463,1,4278255624,1,4279570463,1,4287963173,5,4279174416,6,4287963173,1,4290542181,17,4287963173
DATA 5,4279174416,1,4287963173,1,4279570463,1,4278255624,1,4279570463,2,4284899192,1,4289963178,1
DATA 4282070108,1,4279570463,2,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624
DATA 1,4284899192,1,4293318097,1,4284899192,1,4284172148,1,4278255624,3,4284899192,1,4280491568,1
DATA 4278255624,1,4279174416,1,4281933892,1,4280491568,5,4279174416,10,4287963173,4,4290542181,10,4287963173
DATA 5,4279174416,1,4280491568,1,4281933892,1,4279174416,1,4278255624,1,4280491568,3,4284899192,1
DATA 4278255624,1,4282070108,1,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568,1,4278255624
DATA 1,4284899192,1,4293318097,1,4284899192,1,4282070108,1,4279570463,1,4289963178,2,4284899192,1
DATA 4280491568,1,4278255624,1,4280491568,1,4287963173,1,4278255624,4,4279174416,11,4287963173,5,4290542181
DATA 10,4287963173,5,4279174416,1,4287963173,1,4279570463,1,4278255624,1,4280491568,2,4284899192,1
DATA 4289963178,1,4279570463,1,4282070108,1,4284899192,1,4289963178,1,4284899192,1,4278255624,2,4280491568
DATA 1,4278255624,1,4284899192,1,4293318097,1,4284899192,1,4282070108,1,4279570463,1,4289963178,2
DATA 4284899192,1,4280491568,1,4278255624,1,4279570463,1,4287963173,5,4279174416,10,4287963173,1,4290542181
DATA 1,4294093953,2,4294765526,1,4294093953,1,4290542181,10,4287963173,5,4279174416,1,4287963173,1
DATA 4279174416,1,4278255624,1,4280491568,3,4284899192,1,4279174416,1,4282070108,1,4284899192,1,4289963178
DATA 1,4284899192,1,4278255624,1,4280491568,1,4281933892,1,4278255624,1,4284899192,1,4293318097,1
DATA 4284899192,1,4282070108,1,4279570463,1,4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279570463
DATA 1,4287963173,5,4279174416,10,4287963173,1,4290542181,1,4294093953,3,4294765526,1,4290542181,10
DATA 4287963173,5,4279174416,1,4287963173,1,4279174416,1,4278255624,1,4280491568,3,4284899192,1,4279174416
DATA 1,4282070108,1,4284899192,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4281933892,1
DATA 4278255624,1,4284899192,1,4293318097,1,4284899192,1,4282070108,1,4279570463,1,4289963178,2,4284899192
DATA 1,4280491568,1,4278255624,1,4279570463,1,4287963173,5,4279174416,9,4287963173,2,4290542181,4
DATA 4294093953,1,4290542181,10,4287963173,5,4279174416,1,4287963173,1,4279174416,1,4278255624,1,4280491568
DATA 3,4284899192,1,4279174416,1,4282070108,1,4284172148,1,4289963178,1,4284899192,1,4278255624,1
DATA 4280491568,1,4281933892,1,4278255624,1,4284899192,1,4289963178,1,4284899192,1,4282070108,1,4279570463
DATA 1,4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279570463,1,4287963173,5,4279174416,10
DATA 4287963173,6,4290542181,10,4287963173,5,4279174416,1,4287963173,1,4279174416,1,4278255624,1,4280491568
DATA 3,4284899192,1,4279174416,1,4282070108,1,4284172148,1,4289963178,1,4284899192,1,4278255624,1
DATA 4280491568,1,4281933892,1,4278255624,1,4284899192,1,4289963178,1,4284899192,1,4282070108,1,4279570463
DATA 1,4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279570463,1,4287963173,5,4279174416,11
DATA 4287963173,5,4290542181,10,4287963173,5,4279174416,1,4287963173,1,4279174416,1,4278255624,1,4280491568
DATA 3,4284899192,1,4279174416,1,4281933892,1,4284172148,1,4289963178,1,4284899192,1,4278255624,1
DATA 4280491568,1,4281933892,1,4278255624,1,4284899192,1,4289963178,1,4284172148,1,4282070108,1,4279174416
DATA 1,4289963178,2,4284899192,1,4280491568,1,4278255624,1,4279570463,1,4287963173,6,4279174416,10
DATA 4287963173,1,4290542181,1,4287963173,2,4290542181,11,4287963173,5,4279174416,1,4287963173,1,4279174416
DATA 1,4278255624,1,4280491568,3,4284899192,1,4279174416,1,4281933892,1,4282070108,1,4289963178,1
DATA 4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1,4284172148
DATA 1,4282070108,1,4279174416,1,4289963178,2,4284899192,1,4284172148,1,4279570463,1,4278255624,1
DATA 4279570463,1,4287963173,5,4279174416,24,4287963173,5,4279174416,1,4281933892,1,4279570463,1,4278255624
DATA 1,4279174416,2,4284172148,1,4284899192,1,4284172148,1,4279174416,1,4281933892,1,4282070108,1
DATA 4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178
DATA 1,4284172148,1,4282070108,1,4279174416,1,4279570463,3,4284899192,1,4279174416,1,4278255624,1
DATA 4279570463,1,4287963173,6,4279174416,23,4287963173,5,4279174416,1,4287963173,1,4279174416,1,4278255624
DATA 1,4279174416,3,4284899192,2,4279174416,1,4281933892,1,4282070108,1,4289963178,1,4284899192,1
DATA 4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1,4284172148,1,4282070108
DATA 1,4281933892,1,4279174416,2,4284899192,1,4284172148,1,4280491568,1,4278255624,1,4279174416,1
DATA 4281933892,1,4279570463,5,4279174416,22,4287963173,5,4279174416,1,4279570463,1,4281933892,1,4279174416
DATA 1,4278255624,1,4280491568,3,4284899192,1,4279174416,1,4281933892,2,4282070108,1,4289963178,1
DATA 4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1,4284172148
DATA 2,4282070108,1,4279174416,1,4284172148,2,4284899192,1,4284172148,2,4278255624,1,4279570463,1
DATA 4287963173,5,4279174416,22,4287963173,5,4279174416,1,4287963173,1,4279570463,2,4278255624,2,4284899192
DATA 1,4284172148,1,4282070108,1,4278255624,2,4281933892,1,4282070108,1,4289963178,1,4284899192,1
DATA 4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,3,4282070108,1,4279570463
DATA 1,4279174416,2,4284899192,1,4284172148,1,4280491568,1,4278255624,1,4279174416,1,4283641438,1
DATA 4279570463,5,4279174416,20,4287963173,3,4279174416,2,4287963173,1,4279174416,1,4281933892,1,4279174416
DATA 1,4278255624,1,4280491568,2,4284899192,1,4284172148,1,4279174416,1,4279570463,2,4281933892,1
DATA 4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148
DATA 1,4289963178,4,4282070108,1,4279174416,4,4284899192,1,4279174416,1,4278255624,1,4279174416,1
DATA 4287963173,1,4279570463,5,4279174416,17,4287963173,5,4279174416,2,4287963173,1,4281933892,1,4279174416
DATA 2,4278255624,2,4284899192,1,4284172148,1,4282070108,1,4279174416,2,4282070108,1,4281933892,1
DATA 4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148
DATA 1,4289963178,4,4282070108,1,4279570463,1,4280491568,3,4284899192,1,4282070108,2,4278255624,1
DATA 4281933892,1,4287963173,7,4279174416,14,4287963173,5,4279174416,3,4287963173,1,4281933892,2,4278255624
DATA 1,4282070108,2,4284899192,1,4284172148,1,4280491568,1,4279570463,2,4282070108,1,4281933892,1
DATA 4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148
DATA 1,4289963178,4,4282070108,1,4281933892,1,4279174416,3,4284899192,1,4289963178,1,4279570463,2
DATA 4278255624,2,4281933892,8,4279174416,10,4287963173,6,4279174416,3,4287963173,1,4281933892,2,4278255624
DATA 1,4280491568,1,4289963178,1,4284899192,1,4284172148,1,4282070108,1,4279174416,1,4281933892,2
DATA 4282070108,1,4281933892,1,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108
DATA 1,4278255624,1,4284172148,1,4289963178,5,4282070108,1,4279174416,1,4280491568,1,4284172148,2
DATA 4284899192,1,4289963178,1,4279570463,1,4279174416,1,4278255624,1,4281933892,1,4287963173,22,4279174416
DATA 3,4287963173,1,4281933892,2,4278255624,1,4280491568,1,4289963178,2,4284899192,1,4284172148,1
DATA 4279570463,1,4279174416,5,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108
DATA 1,4278255624,1,4284172148,1,4289963178,6,4282070108,1,4279174416,1,4281933892,1,4284899192,1
DATA 4284172148,1,4284899192,1,4293318097,1,4280491568,2,4278255624,1,4281933892,1,4287963173,20,4279174416
DATA 3,4287963173,1,4280491568,2,4278255624,1,4280491568,1,4293318097,1,4284899192,1,4284172148,1
DATA 4284899192,1,4280491568,1,4278255624,1,4281933892,5,4282070108,1,4289963178,1,4284899192,1,4278255624
DATA 1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1,4282070108,1,4281933892,4
DATA 4282070108,1,4280491568,1,4279174416,1,4281933892,3,4284899192,1,4289963178,1,4279570463,1,4278255624
DATA 1,4279174416,1,4280491568,1,4287963173,1,4280491568,17,4279174416,3,4287963173,1,4279570463,2
DATA 4278255624,1,4280491568,1,4289963178,3,4284899192,1,4281933892,1,4279174416,1,4280491568,6,4282070108
DATA 1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1
DATA 4289963178,1,4282070108,1,4281933892,5,4282070108,1,4279570463,1,4279174416,2,4284899192,1,4284172148
DATA 1,4289963178,1,4284899192,1,4280491568,3,4278255624,1,4281933892,1,4287963173,1,4280491568,14
DATA 4279174416,1,4281933892,1,4287963173,1,4280491568,3,4278255624,1,4280491568,2,4289963178,1,4284172148
DATA 1,4284899192,1,4284172148,1,4279174416,1,4280491568,5,4282070108,1,4281933892,1,4282070108,1
DATA 4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178
DATA 1,4282070108,2,4281933892,2,4280491568,1,4281933892,1,4282070108,1,4281933892,2,4279570463,1
DATA 4284172148,1,4284899192,1,4284172148,2,4289963178,1,4280491568,1,4279570463,1,4278255624,2,4279174416
DATA 1,4281933892,2,4287963173,1,4280491568,8,4279570463,1,4281933892,2,4287963173,1,4281933892,1
DATA 4279174416,2,4278255624,1,4279570463,1,4281933892,1,4293318097,1,4289963178,1,4284172148,1,4284899192
DATA 1,4284172148,1,4279174416,1,4279570463,1,4281933892,1,4282070108,1,4281933892,1,4280491568,3
DATA 4281933892,1,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624
DATA 1,4284172148,1,4289963178,1,4282070108,1,4281933892,1,4282070108,2,4284899192,1,4282070108,1
DATA 4281933892,1,4282070108,1,4281933892,2,4279570463,1,4284172148,1,4284899192,1,4284172148,1,4284899192
DATA 1,4293318097,1,4289963178,1,4280491568,3,4278255624,2,4279174416,1,4281933892,8,4287963173,1
DATA 4281933892,2,4279174416,3,4278255624,1,4281933892,1,4289963178,1,4293318097,1,4284899192,1,4284172148
DATA 1,4284899192,1,4284172148,1,4279174416,1,4279570463,1,4281933892,1,4282070108,1,4281933892,1
DATA 4284172148,2,4284899192,1,4282070108,1,4281933892,1,4282070108,1,4289963178,1,4284899192,1,4278255624
DATA 1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1,4282070108,1,4280491568,1
DATA 4284899192,1,4289963178,1,4294093953,1,4284899192,1,4279570463,2,4282070108,1,4281933892,1,4279570463
DATA 1,4278255624,1,4282070108,2,4284899192,1,4284172148,1,4284899192,1,4293318097,1,4289963178,1
DATA 4284899192,1,4279570463,3,4278255624,6,4279174416,6,4278255624,1,4284899192,2,4289963178,1,4284899192
DATA 1,4284172148,2,4284899192,1,4282070108,1,4278255624,1,4279570463,1,4281933892,2,4282070108,1
DATA 4280491568,1,4284899192,1,4293318097,1,4290542181,1,4280491568,1,4281933892,1,4282070108,1,4289963178
DATA 1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178,1
DATA 4282070108,1,4280491568,1,4281933892,1,4284899192,1,4289963178,1,4284899192,1,4279570463,3,4282070108
DATA 1,4281933892,2,4279570463,1,4281933892,1,4284172148,1,4284899192,1,4284172148,1,4284899192,3
DATA 4289963178,2,4284899192,1,4279570463,8,4278255624,1,4281933892,2,4284899192,3,4289963178,1,4284899192
DATA 1,4284172148,1,4284899192,1,4284172148,1,4280491568,1,4279570463,1,4280491568,3,4281933892,1
DATA 4282070108,2,4280491568,2,4290542181,2,4280491568,1,4282070108,1,4289963178,1,4284899192,1,4278255624
DATA 1,4280491568,1,4282070108,1,4278255624,1,4282070108,1,4289963178,1,4282070108,1,4281933892,5
DATA 4280491568,5,4282070108,1,4280491568,1,4278255624,1,4280491568,1,4282070108,1,4284172148,1,4284899192
DATA 2,4284172148,1,4289963178,2,4293318097,1,4289963178,8,4284899192,1,4289963178,2,4293318097,1
DATA 4289963178,1,4284172148,1,4282070108,1,4284899192,1,4284172148,1,4282070108,1,4279570463,1,4278255624
DATA 1,4280491568,1,4282070108,3,4281933892,1,4282070108,5,4280491568,1,4281933892,1,4282070108,1
DATA 4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4282070108,1,4289963178
DATA 1,4282070108,2,4281933892,2,4279570463,1,4280491568,7,4282070108,1,4280491568,1,4279570463,1
DATA 4279174416,1,4280491568,1,4282070108,1,4284172148,1,4284899192,3,4284172148,1,4289963178,8,4293318097
DATA 1,4289963178,1,4282070108,2,4284172148,1,4284899192,1,4284172148,1,4281933892,1,4280491568,2
DATA 4279570463,1,4280491568,5,4282070108,1,4281933892,1,4282070108,1,4280491568,2,4279570463,1,4281933892
DATA 2,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1
DATA 4282070108,1,4289963178,1,4282070108,1,4281933892,13,4282070108,1,4281933892,1,4279174416,1,4278255624
DATA 1,4279570463,4,4280491568,5,4279570463,5,4280491568,2,4281933892,3,4280491568,1,4279174416,1
DATA 4278255624,1,4280491568,2,4282070108,1,4281933892,5,4282070108,1,4281933892,4,4282070108,1,4281933892
DATA 1,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1
DATA 4282070108,1,4289963178,1,4282070108,1,4280491568,13,4281933892,1,4279570463,1,4281933892,8,4289963178
DATA 11,4293318097,3,4289963178,1,4280491568,1,4279570463,15,4281933892,1,4289963178,1,4284899192,1
DATA 4278255624,1,4280491568,1,4282070108,1,4278255624,1,4283641438,1,4289963178,14,4284899192,1,4280491568
DATA 1,4282070108,1,4289963178,1,4284899192,1,4282070108,4,4283641438,1,4284172148,1,4283641438,1
DATA 4284172148,1,4283641438,2,4284172148,8,4282070108,1,4281933892,1,4284899192,1,4289963178,1,4281933892
DATA 1,4284172148,2,4289963178,5,4284899192,2,4289963178,1,4284899192,2,4289963178,2,4284899192,1
DATA 4289963178,1,4284899192,1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4284172148,1,4289963178
DATA 1,4284172148,8,4282070108,3,4284172148,1,4282070108,1,4284899192,1,4280491568,1,4284172148,1
DATA 4289963178,1,4279570463,5,4279174416,1,4278255624,1,4284899192,2,4289963178,1,4279570463,1,4278255624
DATA 1,4284172148,2,4289963178,1,4284899192,1,4278255624,4,4279174416,1,4279570463,1,4284899192,1
DATA 4280491568,1,4282070108,1,4289963178,9,4284172148,3,4282070108,1,4284172148,1,4289963178,1,4284899192
DATA 1,4278255624,1,4280491568,1,4282070108,1,4278255624,1,4282070108,1,4289963178,1,4282070108,1
DATA 4280491568,2,4284899192,9,4281933892,1,4284172148,1,4280491568,1,4282070108,1,4284899192,1,4279174416
DATA 5,4279570463,1,4284899192,1,4289963178,1,4284172148,1,4284899192,1,4289963178,1,4279570463,1
DATA 4281933892,2,4289963178,1,4282070108,5,4279570463,1,4279174416,1,4284899192,1,4280491568,1,4281933892
DATA 1,4284172148,1,4280491568,7,4281933892,1,4280491568,2,4284899192,1,4280491568,1,4282070108,1
DATA 4289963178,1,4284899192,1,4278255624,1,4279570463,1,4282070108,1,4278255624,1,4282070108,1,4289963178
DATA 1,4281933892,1,4284899192,2,4289963178,1,4284172148,1,4280491568,6,4282070108,1,4281933892,1
DATA 4284172148,1,4279570463,1,4282070108,1,4284899192,1,4279174416,5,4279570463,2,4289963178,1,4284899192
DATA 1,4289963178,1,4293318097,1,4280491568,1,4278255624,1,4284899192,1,4289963178,1,4278255624,6
DATA 4279570463,1,4284899192,2,4280491568,1,4284172148,1,4281933892,3,4282070108,1,4281933892,2,4282070108
DATA 1,4280491568,1,4282070108,2,4289963178,1,4284172148,1,4281933892,1,4289963178,1,4284899192,1
DATA 4278255624,1,4279570463,1,4282070108,1,4278255624,1,4282070108,1,4289963178,1,4280491568,1,4284172148
DATA 2,4284899192,1,4284172148,1,4279570463,1,4282070108,1,4281933892,4,4282070108,1,4281933892,1
DATA 4284172148,1,4279570463,1,4282070108,1,4284899192,1,4279174416,5,4279570463,2,4289963178,1,4284899192
DATA 1,4289963178,1,4293318097,1,4280491568,1,4281933892,2,4289963178,1,4282070108,5,4279570463,1
DATA 4279174416,1,4284899192,2,4280491568,1,4284172148,1,4281933892,2,4282070108,1,4281933892,1,4282070108
DATA 1,4281933892,1,4282070108,1,4280491568,1,4282070108,2,4284899192,1,4284172148,1,4279570463,1
DATA 4289963178,1,4284172148,1,4278255624,1,4279570463,1,4282070108,1,4278255624,1,4284172148,1,4289963178
DATA 1,4282070108,1,4279570463,2,4282070108,1,4279570463,1,4281933892,1,4282070108,6,4281933892,1
DATA 4282070108,1,4279570463,1,4282070108,1,4284899192,1,4279570463,1,4279174416,1,4279570463,3,4279174416
DATA 1,4284899192,1,4280491568,1,4278255624,1,4279570463,1,4289963178,1,4279174416,1,4284172148,2
DATA 4289963178,1,4284899192,1,4278255624,2,4279174416,1,4279570463,1,4279174416,1,4280491568,1,4284899192
DATA 2,4280491568,1,4282070108,6,4281933892,1,4282070108,1,4281933892,1,4279570463,2,4282070108,1
DATA 4279570463,1,4282070108,1,4289963178,1,4284899192,1,4278255624,1,4279570463,1,4282070108,1,4278255624
DATA 1,4280491568,2,4284899192,1,4282070108,2,4279174416,10,4282070108,1,4279570463,1,4282070108,1
DATA 4289963178,1,4284899192,3,4280491568,3,4281933892,3,4282070108,1,4281933892,1,4282070108,4,4281933892
DATA 3,4282070108,1,4281933892,1,4280491568,1,4284899192,1,4289963178,2,4280491568,1,4284172148,9
DATA 4282070108,2,4279174416,1,4282070108,2,4284899192,1,4281933892,1,4278255624,1,4279570463,1,4282070108
DATA 2,4278255624,1,4280491568,14,4284899192,1,4281933892,1,4279570463,1,4282070108,4,4284899192,16
DATA 4289963178,2,4284899192,1,4282070108,1,4279174416,1,4282070108,1,4289963178,13,4284899192,1,4280491568
DATA 1,4278255624,2,4279174416,1,4282070108,1,4278255624,1,4279174416,1,4278255624,1,4280491568,1
DATA 4281933892,11,4280491568,1,4281933892,1,4279570463,1,4278255624,1,4279570463,4,4282070108,17,4281933892
DATA 1,4282070108,1,4279570463,1,4278255624,1,4279570463,13,4281933892,1,4280491568,1,4278255624,3
DATA 4279174416,1,4282070108,1,4278255624,2,4279174416,56,4278255624,1,4279174416,2,4278255624,1,4279174416
DATA 1,4282070108,1,4278255624,62,4279570463,1772,18,4279174416,1,4278255624,26,4279174416,1,4278255624
DATA 1,4279174416,2,4278255624,1,4279174416,1,4279570463,1,4279174416,1,4278255624,9,4279174416,1
DATA 4278255624,1,4281933892,1,4278255624,1,4279570463,47,4280491568,1,4279174416,1,4278255624,1,4279570463
DATA 1,4280491568,1,4279570463,8,4280491568,1,4279174416,1,4281933892,1,4278255624,1,4280491568,16
DATA 4282070108,26,4284172148,3,4282070108,1,4284172148,1,4281933892,1,4280491568,1,4282070108,2,4289963178
DATA 1,4278255624,6,4282070108,2,4284172148,1,4279174416,1,4281933892,1,4278255624,1,4280491568,46
DATA 4282070108,1,4278255624,1,4289963178,1,4294765526,1,4293318097,1,4289963178,1,4280491568,1,4279174416
DATA 7,4282070108,1,4279174416,1,4281933892,1,4278255624,1,4280491568,7,4282070108,1,4281933892,3
DATA 4278255624,1,4279570463,32,4282070108,1,4280491568,1,4278255624,1,4284899192,1,4294765526,1,4294093953
DATA 1,4289288031,1,4294093953,1,4282070108,1,4278255624,7,4282070108,1,4279174416,1,4281933892,1
DATA 4279174416,1,4280491568,6,4282070108,1,4280491568,1,4278255624,1,4282070108,2,4284899192,2,4279570463
DATA 30,4282070108,1,4280491568,1,4279570463,1,4284899192,1,4294765526,1,4294093953,2,4290542181,1
DATA 4294093953,1,4282070108,1,4278255624,7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568
DATA 5,4282070108,1,4284172148,1,4280491568,1,4279174416,1,4289963178,2,4294765526,1,4284899192,1
DATA 4279174416,1,4279570463,14,4282070108,1,4283641438,1,4282070108,3,4284172148,9,4282070108,1,4281933892
DATA 1,4278255624,1,4284899192,1,4294765526,3,4294093953,1,4290542181,1,4294093953,1,4282070108,1
DATA 4278255624,7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568,5,4282070108,1,4281933892
DATA 1,4279174416,1,4283641438,1,4293318097,1,4289963178,1,4293318097,1,4294765526,1,4289963178,1
DATA 4279174416,1,4279570463,15,4282070108,3,4284172148,1,4283641438,2,4282070108,1,4283641438,4,4282070108
DATA 1,4281933892,1,4278255624,1,4284899192,1,4294765526,1,4294093953,1,4290542181,4,4294093953,1
DATA 4283641438,1,4278255624,7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568,5,4282070108
DATA 1,4279174416,1,4281933892,1,4293318097,1,4290542181,2,4289288031,1,4290542181,2,4294765526,1
DATA 4281933892,1,4278255624,1,4279570463,14,4282070108,2,4284172148,8,4282070108,1,4279570463,1,4279174416
DATA 1,4293318097,1,4294765526,6,4294093953,1,4283641438,1,4278255624,7,4282070108,1,4279174416,1
DATA 4281933892,1,4279174416,1,4280491568,4,4282070108,1,4284172148,1,4279570463,1,4283641438,1,4293318097
DATA 1,4290542181,1,4289288031,3,4290542181,2,4293318097,1,4284899192,1,4278255624,1,4279570463,22
DATA 4282070108,1,4280491568,1,4279174416,1,4289963178,1,4294765526,7,4294093953,1,4283641438,1,4278255624
DATA 7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568,4,4282070108,1,4284172148,1
DATA 4279570463,1,4282070108,1,4293318097,6,4290542181,1,4293318097,1,4294765526,1,4289963178,1,4278255624
DATA 1,4279570463,20,4282070108,1,4279174416,1,4280491568,1,4284899192,1,4294765526,1,4293318097,7
DATA 4294093953,1,4283641438,1,4278255624,7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568
DATA 4,4282070108,1,4284172148,1,4279570463,1,4282070108,1,4293318097,1,4294093953,2,4290542181,3
DATA 4294093953,1,4290542181,1,4293318097,1,4294765526,1,4293318097,2,4280491568,1,4284172148,17,4282070108
DATA 1,4279174416,1,4278255624,1,4281933892,1,4293318097,1,4289963178,1,4294093953,1,4293318097,6
DATA 4294093953,1,4282070108,1,4278255624,7,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568
DATA 4,4282070108,1,4284172148,1,4279570463,1,4281933892,1,4293318097,1,4294093953,2,4290542181,5
DATA 4294093953,1,4293318097,1,4294765526,1,4284899192,1,4278255624,1,4279174416,7,4282070108,1,4279570463
DATA 2,4278255624,1,4279174416,4,4278255624,1,4279174416,1,4279570463,1,4278255624,1,4279174416,1
DATA 4278255624,1,4289963178,7,4294093953,1,4290542181,1,4294093953,1,4283641438,1,4278255624,7,4282070108
DATA 1,4279174416,1,4281933892,1,4279174416,1,4280491568,4,4282070108,1,4284172148,1,4279570463,1
DATA 4281933892,1,4294765526,1,4294093953,4,4290542181,3,4294093953,1,4290542181,1,4289963178,1,4294765526
DATA 1,4289963178,1,4279570463,1,4279174416,1,4281933892,1,4282070108,6,4279174416,3,4278255624,2
DATA 4279174416,5,4278255624,1,4281933892,1,4289963178,9,4294093953,1,4281933892,1,4278255624,7,4282070108
DATA 1,4279174416,1,4281933892,1,4279174416,1,4280491568,5,4282070108,1,4279570463,1,4280491568,1
DATA 4289963178,1,4294093953,2,4290542181,6,4294093953,1,4290542181,1,4293318097,2,4294765526,1,4280491568
DATA 1,4278255624,1,4279174416,1,4278255624,2,4279174416,1,4278255624,1,4279570463,1,4281933892,1
DATA 4280491568,2,4278255624,1,4279570463,1,4280491568,1,4279174416,3,4278255624,1,4279174416,1,4284899192
DATA 1,4289288031,8,4294093953,1,4283641438,1,4278255624,1,4281933892,7,4282070108,1,4279174416,1
DATA 4281933892,1,4279174416,1,4280491568,6,4282070108,1,4279570463,1,4278255624,1,4289963178,1,4294093953
DATA 4,4290542181,4,4294093953,1,4290542181,1,4289963178,1,4294765526,1,4284899192,2,4278255624,1
DATA 4279174416,2,4281933892,1,4279174416,1,4278255624,1,4280491568,1,4281933892,1,4279174416,2,4278255624
DATA 2,4280491568,3,4278255624,1,4280491568,1,4279570463,1,4283641438,4,4294093953,1,4290542181,3
DATA 4294093953,1,4283641438,1,4279174416,1,4284172148,7,4282070108,1,4279174416,1,4281933892,1,4279174416
DATA 1,4280491568,6,4282070108,1,4280491568,1,4279174416,1,4289963178,3,4290542181,7,4294093953,1
DATA 4289288031,1,4278255624,1,4279570463,1,4279174416,3,4278255624,2,4280491568,1,4279570463,1,4279174416
DATA 2,4280491568,2,4278255624,1,4279174416,1,4281933892,1,4280491568,2,4278255624,1,4280491568,1
DATA 4279174416,1,4290542181,2,4294093953,1,4289288031,1,4280491568,1,4289288031,2,4290542181,1,4294093953
DATA 1,4283641438,1,4279174416,8,4282070108,1,4279174416,1,4281933892,1,4279174416,1,4280491568,6
DATA 4282070108,1,4280491568,1,4279174416,1,4289963178,1,4294093953,6,4290542181,3,4294093953,1,4289963178
DATA 1,4283641438,2,4278255624,1,4279570463,1,4278255624,1,4279174416,1,4279570463,1,4284172148,1
DATA 4278255624,1,4282070108,1,4289963178,2,4279570463,2,4278255624,1,4279570463,1,4280491568,1,4278255624
DATA 3,4279570463,1,4281933892,1,4283641438,1,4281933892,1,4283641438,1,4289288031,1,4290542181,1
DATA 4294093953,1,4290542181,1,4294093953,1,4283641438,1,4279174416,8,4282070108,1,4279174416,1,4281933892
DATA 1,4279174416,1,4280491568,6,4282070108,1,4280491568,1,4279174416,1,4289963178,1,4293318097,1
DATA 4294093953,3,4290542181,5,4294093953,1,4290542181,2,4289963178,1,4281933892,1,4279174416,2,4280491568
DATA 1,4278255624,1,4289963178,1,4290542181,1,4284899192,1,4293318097,1,4284172148,1,4279570463,1
DATA 4279174416,2,4278255624,1,4280491568,1,4279174416,1,4279570463,1,4278255624,2,4279174416,1,4278255624
DATA 1,4279570463,1,4283641438,1,4289288031,3,4294093953,1,4293318097,1,4284172148,1,4279174416,8
DATA 4282070108,1,4279174416,1,4280491568,1,4279174416,1,4280491568,6,4282070108,1,4280491568,1,4278255624
DATA 1,4289963178,1,4293318097,2,4294093953,2,4289288031,1,4290542181,1,4294093953,2,4290542181,3
DATA 4289963178,1,4293318097,1,4284899192,1,4278255624,1,4284899192,1,4280491568,1,4281933892,1,4293318097
DATA 1,4294765526,1,4289963178,1,4294765526,1,4289963178,1,4280491568,1,4282070108,1,4279570463,1
DATA 4278255624,1,4279570463,1,4280491568,4,4278255624,1,4279570463,2,4279174416,1,4280491568,1,4290542181
DATA 2,4294093953,1,4294765526,1,4284899192,1,4279174416,8,4282070108,1,4279174416,1,4281933892,1
DATA 4279174416,1,4280491568,2,4282070108,1,4284172148,3,4282070108,1,4280491568,1,4279174416,1,4280491568
DATA 1,4284899192,1,4293318097,1,4294093953,1,4289288031,1,4287963173,1,4290542181,2,4294093953,2
DATA 4290542181,1,4293318097,1,4289963178,1,4293318097,1,4284899192,1,4280491568,1,4293318097,1,4279570463
DATA 1,4293318097,1,4294765526,2,4293318097,1,4294765526,2,4293318097,1,4289963178,2,4280491568,1
DATA 4283641438,1,4280491568,1,4279174416,2,4278255624,1,4280491568,1,4279174416,1,4279570463,3,4280491568
DATA 1,4290542181,1,4294093953,1,4294765526,1,4284899192,1,4279174416,1,4284172148,7,4282070108,1
DATA 4279174416,1,4281933892,1,4278255624,1,4280491568,2,4284172148,2,4282070108,1,4284172148,3,4282070108
DATA 1,4278255624,1,4284899192,1,4290542181,2,4294093953,1,4289288031,3,4287963173,2,4289963178,4
DATA 4293318097,1,4289963178,1,4293318097,1,4289963178,6,4294765526,1,4293318097,1,4294765526,1,4289963178
DATA 1,4280491568,1,4289963178,1,4284899192,1,4282070108,1,4278255624,1,4279570463,1,4280491568,1
DATA 4279570463,3,4279174416,1,4280491568,1,4283641438,1,4290542181,1,4294765526,1,4284899192,1,4278255624
DATA 1,4280491568,2,4282070108,2,4284172148,1,4282070108,1,4284172148,1,4282070108,1,4279174416,1
DATA 4281933892,1,4278255624,1,4281933892,7,4284172148,1,4282070108,1,4278255624,1,4284899192,1,4289963178
DATA 2,4294093953,1,4290542181,1,4289288031,3,4289963178,4,4293318097,2,4294765526,1,4293318097,10
DATA 4294765526,2,4293318097,2,4289963178,1,4279174416,2,4282070108,2,4279570463,1,4278255624,1,4279570463
DATA 1,4279174416,2,4279570463,1,4289963178,1,4293318097,1,4289963178,1,4278255624,1,4282070108,1
DATA 4284172148,1,4282070108,2,4284172148,1,4282070108,1,4284172148,1,4279570463,1,4280491568,1,4278255624
DATA 1,4280491568,7,4284172148,1,4282070108,1,4278255624,1,4280491568,1,4284899192,2,4294093953,1
DATA 4290542181,1,4287963173,1,4289963178,5,4293318097,2,4294765526,2,4293318097,14,4294765526,1,4280491568
DATA 1,4281933892,1,4289963178,1,4282070108,1,4279570463,1,4280491568,1,4279570463,3,4278255624,1
DATA 4280491568,1,4289963178,1,4293318097,1,4278255624,2,4282070108,5,4284172148,1,4279570463,1,4280491568
DATA 1,4278255624,1,4280491568,8,4284172148,1,4281933892,1,4278255624,1,4284899192,1,4293318097,1
DATA 4294093953,1,4290542181,1,4289288031,1,4289963178,2,4293318097,1,4294765526,2,4293318097,2,4294765526
DATA 3,4293318097,13,4294765526,2,4289963178,1,4294765526,1,4289963178,1,4283641438,1,4280491568,1
DATA 4279174416,1,4279570463,2,4279174416,1,4278255624,1,4284172148,1,4284899192,1,4278255624,7,4284172148
DATA 1,4279570463,1,4280491568,1,4278255624,1,4280491568,9,4284172148,1,4279174416,1,4279570463,1
DATA 4284899192,3,4289963178,3,4293318097,6,4294765526,3,4293318097,11,4294765526,1,4293318097,4,4294765526
DATA 1,4289963178,2,4280491568,1,4281933892,1,4280491568,1,4279570463,1,4279174416,1,4284899192,1
DATA 4289963178,1,4279570463,1,4280491568,6,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568
DATA 9,4284172148,1,4279570463,1,4278255624,1,4284172148,1,4293318097,1,4289963178,6,4293318097,5
DATA 4294765526,1,4293318097,1,4289963178,1,4293318097,10,4294765526,1,4293318097,5,4294765526,1,4293318097
DATA 1,4289963178,1,4281933892,2,4280491568,2,4279570463,1,4284899192,1,4289963178,1,4278255624,1
DATA 4283641438,5,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568,7,4284172148,1,4283641438
DATA 1,4279570463,1,4278255624,1,4281933892,3,4289963178,3,4293318097,3,4294765526,1,4293318097,5
DATA 4294765526,2,4289963178,1,4293318097,8,4294765526,3,4293318097,6,4294765526,2,4293318097,1,4283641438
DATA 2,4280491568,2,4281933892,1,4278255624,1,4279570463,1,4283641438,4,4284172148,1,4279570463,1
DATA 4280491568,1,4278255624,1,4280491568,7,4284172148,1,4283641438,1,4278255624,1,4283641438,1,4289963178
DATA 2,4293318097,2,4289963178,3,4293318097,8,4294765526,1,4293318097,2,4289963178,2,4293318097,5
DATA 4294765526,2,4293318097,1,4289963178,1,4293318097,2,4294765526,1,4293318097,1,4282070108,2,4281933892
DATA 1,4293318097,1,4294765526,1,4293318097,1,4284899192,2,4279570463,2,4289963178,1,4279174416,1
DATA 4282070108,4,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568,6,4284172148,1,4282070108
DATA 1,4280491568,1,4278255624,1,4284172148,3,4293318097,1,4289963178,3,4293318097,9,4294765526,2
DATA 4293318097,2,4289963178,2,4293318097,4,4294765526,3,4293318097,1,4294093953,1,4289288031,1,4283641438
DATA 1,4281933892,3,4289963178,1,4293318097,2,4294765526,1,4293318097,2,4284899192,2,4294765526,1
DATA 4279570463,1,4281933892,4,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568,6,4284172148
DATA 1,4280491568,1,4278255624,1,4283641438,1,4289963178,8,4293318097,1,4294765526,1,4293318097,1
DATA 4290542181,2,4284899192,1,4283641438,1,4284899192,3,4294093953,1,4293318097,2,4289963178,1,4293318097
DATA 5,4294765526,1,4293318097,1,4294093953,1,4283641438,1,4281933892,1,4289963178,1,4293318097,7
DATA 4294765526,2,4293318097,1,4294765526,1,4293318097,1,4280491568,1,4279174416,1,4281933892,3,4284172148
DATA 1,4279570463,1,4280491568,1,4278255624,1,4280491568,6,4284172148,1,4280491568,1,4279174416,1
DATA 4289963178,2,4293318097,1,4289963178,6,4293318097,1,4294765526,1,4293318097,4,4289963178,1,4280491568
DATA 1,4283641438,1,4281933892,1,4283641438,1,4294093953,3,4293318097,5,4294765526,1,4293318097,1
DATA 4281933892,1,4289288031,1,4293318097,7,4294765526,4,4293318097,2,4294765526,1,4293318097,1,4281933892
DATA 1,4280491568,3,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568,6,4284172148,1
DATA 4280491568,1,4278255624,1,4289963178,2,4293318097,2,4289963178,3,4293318097,10,4294765526,1,4293318097
DATA 1,4284172148,1,4280491568,1,4290542181,3,4293318097,5,4294765526,1,4289288031,8,4294765526,5
DATA 4293318097,3,4294765526,1,4282070108,1,4280491568,3,4284172148,1,4279570463,1,4280491568,1,4278255624
DATA 1,4280491568,6,4284172148,1,4281933892,1,4279174416,1,4289963178,2,4293318097,3,4289963178,4
DATA 4293318097,5,4294765526,1,4293318097,4,4294765526,1,4289963178,1,4289288031,4,4293318097,2,4294765526
DATA 1,4293318097,1,4294765526,1,4289963178,7,4294765526,1,4293318097,1,4294765526,4,4293318097,3
DATA 4294765526,1,4281933892,1,4280491568,3,4284172148,1,4279570463,1,4280491568,1,4278255624,1,4280491568
DATA 5,4284172148,1,4282070108,1,4279570463,1,4278255624,1,4289963178,2,4293318097,3,4289963178,5
DATA 4293318097,5,4294765526,2,4293318097,3,4294765526,2,4289963178,2,4293318097,4,4294765526,1,4293318097
DATA 8,4294765526,8,4293318097,1,4283641438,1,4278255624,1,4281933892,3,4284172148,1,4279570463,1
DATA 4280491568,1,4278255624,1,4280491568,5,4284172148,2,4279570463,1,4284899192,1,4289963178,4,4293318097
DATA 3,4289963178,4,4293318097,6,4294765526,1,4293318097,2,4294765526,1,4293318097,2,4289963178,1
DATA 4293318097,4,4294765526,1,4293318097,7,4294765526,8,4293318097,1,4294765526,5,4289963178,1,4284172148
DATA 1,4279174416,1,4280491568,1,4278255624,1,4280491568,5,4284172148,1,4279570463,1,4280491568,1
DATA 4293318097,2,4289963178,4,4293318097,3,4289963178,5,4293318097,8,4294765526,1,4293318097,1,4289963178
DATA 2,4293318097,3,4294765526,1,4293318097,5,4294765526,6,4293318097,3,4294765526,1,4293318097,1
DATA 4294765526,1,4293318097,1,4279570463,1,4281933892,3,4284172148,1,4279570463,1,4280491568,1,4278255624
DATA 1,4280491568,5,4284172148,2,4280491568,1,4293318097,2,4289963178,6,4293318097,3,4289963178,5
DATA 4293318097,6,4294765526,1,4293318097,2,4289963178,2,4293318097,3,4294093953,1,4293318097,4,4294765526
DATA 4,4293318097,1,4294765526,2,4293318097,3,4289963178,1,4293318097,1,4289963178,1,4278255624,1
DATA 4281933892,3,4284172148,1,4279570463,1,4280491568,1,4279174416,1,4280491568,5,4284172148,1,4279570463
DATA 1,4279174416,4,4289963178,1,4293318097,5,4294765526,8,4293318097,2,4294765526,2,4293318097,1
DATA 4294765526,1,4293318097,1,4289963178,1,4290542181,5,4294093953,1,4290542181,5,4294765526,1,4293318097
DATA 6,4289963178,3,4293318097,1,4280491568,1,4278255624,1,4281933892,3,4284172148,1,4279570463,1
DATA 4280491568,1,4279174416,1,4280491568,5,4284172148,1,4282070108,1,4284899192,1,4289963178,1,4294765526
DATA 7,4293318097,3,4289963178,12,4293318097,1,4290542181,1,4287963173,1,4290542181,3,4294093953,2
DATA 4289288031,5,4294765526,3,4293318097,6,4294765526,1,4293318097,1,4284899192,3,4289963178,2,4284172148
DATA 1,4279570463,1,4280491568,1,4279174416,1,4280491568,3,4284172148,1,4284899192,1,4289963178,1
DATA 4293318097,1,4289963178,1,4283641438,4,4289963178,6,4293318097,7,4289963178,1,4293318097,3,4294765526
DATA 3,4293318097,1,4290542181,1,4279570463,1,4289288031,1,4294093953,1,4290542181,1,4281933892,1
DATA 4293318097,2,4294765526,1,4293318097,3,4294765526,6,4289963178,2,4293318097,1,4290542181,1,4279174416
DATA 1,4284172148,3,4289963178,1,4284172148,1,4279570463,1,4280491568,1,4279174416,1,4280491568,2
DATA 4284172148,1,4293318097,1,4289963178,1,4284899192,1,4284172148,1,4282070108,1,4279570463,1,4278255624
DATA 1,4290542181,1,4293318097,4,4294765526,1,4293318097,2,4289963178,1,4293318097,6,4294765526,7
DATA 4293318097,1,4294765526,1,4289963178,1,4287963173,2,4289288031,1,4293318097,2,4294765526,5,4293318097
DATA 1,4289963178,4,4293318097,1,4289963178,1,4293318097,1,4290542181,1,4278255624,3,4282070108,1
DATA 4284172148,1,4284899192,1,4284172148,1,4279174416,1,4280491568,1,4279570463,1,4280491568,3,4284172148
DATA 3,4282070108,1,4284172148,2,4284899192,4,4293318097,3,4289963178,1,4293318097,1,4294765526,1
DATA 4293318097,2,4289963178,3,4284899192,1,4289963178,2,4293318097,2,4294765526,5,4293318097,1,4289963178
DATA 1,4287963173,1,4289963178,1,4294765526,5,4293318097,1,4294765526,2,4289963178,4,4293318097,2
DATA 4294765526,1,4289963178,1,4282070108,6,4284172148,1,4279570463,1,4280491568,1,4279174416,1,4280491568
DATA 3,4284172148,1,4282070108,1,4284899192,1,4289963178,1,4293318097,1,4289963178,1,4282070108,1
DATA 4280491568,1,4290542181,2,4289963178,2,4293318097,1,4294765526,2,4293318097,4,4289963178,2,4293318097
DATA 2,4289963178,8,4293318097,1,4294765526,1,4283641438,1,4290542181,3,4293318097,1,4294765526,2
DATA 4293318097,3,4289963178,1,4293318097,2,4289963178,1,4293318097,1,4289963178,1,4282070108,1,4281933892
DATA 1,4284899192,1,4293318097,1,4289963178,1,4284899192,3,4284172148,1,4279570463,1,4280491568,1
DATA 4279174416,1,4280491568,3,4284172148,2,4289963178,1,4284899192,1,4284172148,1,4282070108,1,4281933892
DATA 1,4278255624,1,4284899192,1,4289963178,4,4293318097,2,4289963178,1,4293318097,3,4294765526,1
DATA 4293318097,1,4289963178,1,4290542181,1,4289963178,7,4293318097,1,4289963178,1,4289288031,3,4287963173
DATA 1,4289288031,7,4289963178,2,4293318097,1,4294765526,1,4293318097,1,4289963178,1,4278255624,1
DATA 4279174416,1,4283641438,1,4284172148,3,4289963178,2,4284172148,1,4279570463,1,4280491568,1,4279174416
DATA 1,4280491568,2,4284172148,1,4284899192,1,4289963178,1,4284172148,1,4282070108,2,4284172148,1
DATA 4282070108,1,4278255624,1,4284899192,4,4289963178,5,4293318097,3,4289963178,2,4293318097,1,4289963178
DATA 1,4290542181,5,4289963178,3,4289288031,3,4294093953,1,4289288031,2,4284899192,1,4289963178,3
DATA 4293318097,1,4289963178,2,4293318097,2,4294765526,1,4284899192,1,4278255624,5,4284172148,1,4289963178
DATA 2,4284172148,1,4279570463,1,4280491568,1,4279174416,1,4280491568,7,4284172148,1,4281933892,1
DATA 4278255624,1,4284899192,1,4289963178,2,4284899192,2,4289963178,1,4293318097,1,4294765526,1,4293318097
DATA 3,4289963178,3,4293318097,5,4289963178,1,4289288031,1,4284899192,1,4289288031,1,4290542181,5
DATA 4294093953,3,4294765526,2,4293318097,2,4289963178,2,4293318097,1,4294765526,1,4293318097,1,4284899192
DATA 2,4280491568,8,4284172148,1,4279570463,1,4280491568,1,4279174416,1,4280491568,6,4284172148,1
DATA 4281933892,1,4278255624,1,4289963178,1,4293318097,2,4289963178,2,4284899192,4,4289963178,1,4293318097
DATA 1,4289963178,1,4293318097,1,4294765526,1,4293318097,5,4289963178,13,4293318097,3,4289963178,1
DATA 4293318097,2,4294765526,2,4293318097,1,4282070108,1,4278255624,9,4284172148,1,4279570463,1,4280491568
DATA 1,4279174416,1,4280491568,5,4284172148,1,4281933892,1,4280491568,1,4284899192,3,4289963178,1
DATA 4293318097,3,4289963178,1,4290542181,3,4289963178,2,4293318097,3,4289963178,1,4293318097,2,4289963178
DATA 1,4290542181,2,4289963178,7,4293318097,1,4294765526,1,4293318097,2,4289963178,1,4284899192,1
DATA 4290542181,1,4293318097,2,4294765526,2,4293318097,1,4289963178,1,4281933892,1,4279174416,9,4284172148
DATA 1,4279570463,1,4280491568,1,4279174416,1,4280491568,4,4284172148,1,4282070108,1,4283641438,1
DATA 4289963178,1,4293318097,2,4289963178,7,4293318097,2,4289963178,1,4293318097,1,4289963178,2,4290542181
DATA 3,4289963178,1,4290542181,1,4289288031,2,4284899192,3,4289963178,4,4293318097,2,4289963178,1
DATA 4284899192,1,4290542181,1,4289963178,6,4293318097,1,4281933892,1,4279174416,1,4281933892,9,4284172148
DATA 1,4279570463,1,4280491568,1,4279174416,1,4280491568,4,4284172148,1,4279174416,1,4284172148,3
DATA 4289963178,3,4293318097,3,4294765526,8,4293318097,1,4289963178,2,4290542181,3,4289963178,4,4284899192
DATA 1,4290542181,2,4289963178,1,4290542181,2,4284899192,1,4290542181,1,4289963178,4,4293318097,2
DATA 4294765526,1,4289963178,1,4279570463,1,4280491568,10,4284172148,1,4279570463,1,4280491568,1,4279570463
DATA 1,4280491568,3,4284172148,1,4282070108,1,4280491568,1,4279570463,1,4282070108,1,4289963178,3
DATA 4293318097,6,4294765526,2,4293318097,4,4294765526,1,4293318097,1,4289963178,1,4293318097,7,4289963178
DATA 4,4284899192,2,4289963178,4,4293318097,4,4294765526,1,4293318097,1,4283641438,1,4279174416,10
DATA 4284172148,1,4279570463,1,4280491568,1,4279570463,1,4280491568,2,4284172148,1,4282070108,1,4278255624
DATA 1,4284899192,4,4293318097,17,4294765526,2,4293318097,9,4289963178,4,4293318097,7,4294765526,1
DATA 4289963178,1,4282070108,1,4279570463,9,4284172148,1,4279570463,1,4280491568,1,4279570463,1,4280491568
DATA 1,4284172148,1,4281933892,2,4278255624,1,4289963178,1,4293318097,3,4289963178,1,4293318097,18
DATA 4294765526,3,4293318097,3,4289963178,6,4293318097,4,4294765526,1,4293318097,4,4294765526,1,4289963178
DATA 1,4278255624,1,4280491568,8,4284172148,1,4279570463,1,4280491568,1,4279570463,1,4280491568,1
DATA 4283641438,1,4278255624,1,4284899192,1,4289963178,2,4293318097,3,4289963178,2,4293318097,10,4294765526
DATA 2,4293318097,8,4294765526,8,4293318097,2,4294765526,1,4293318097,6,4294765526,2,4293318097,1
DATA 4289963178,1,4279174416,1,4282070108,7,4284172148,1,4279570463,2,4280491568,1,4279174416,1,4279570463
DATA 1,4284172148,1,4293318097,1,4294765526,8,4293318097,10,4294765526,4,4293318097,7,4294765526,4
DATA 4293318097,1,4294765526,2,4293318097,9,4294765526,1,4289963178,1,4280491568,1,4283641438,8,4284172148
DATA 1,4279570463,2,4280491568,1,4278255624,1,4279570463,2,4293318097,2,4289963178,4,4293318097,2
DATA 4294765526,5,4293318097,7,4294765526,5,4293318097,8,4294765526,2,4293318097,1,4294765526,1,4293318097
DATA 6,4294765526,1,4293318097,2,4294765526,1,4293318097,1,4283641438,1,4279570463,8,4284172148,1
DATA 4279570463,2,4280491568,1,4279174416,1,4281933892,2,4293318097,1,4289963178,5,4293318097,3,4294765526
DATA 5,4293318097,7,4294765526,5,4293318097,8,4294765526,1,4293318097,8,4294765526,2,4293318097,2
DATA 4294765526,1,4293318097,1,4283641438,1,4281933892,7,4284172148,3,4279570463,1,4281933892,2,4289963178
DATA 6,4293318097,6,4294765526,4,4293318097,7,4294765526,5,4293318097,15,4294765526,3,4293318097,2
DATA 4294765526,1,4293318097,1,4289963178,1,4278255624,1,4283641438,6,4284172148,3,4279570463,1,4282070108
DATA 1,4293318097,1,4289963178,2,4293318097,1,4289963178,1,4293318097,11,4294765526,2,4293318097,7
DATA 4294765526,5,4293318097,4,4294765526,1,4293318097,7,4294765526,4,4293318097,3,4294765526,1,4289963178
DATA 1,4279570463,1,4279174416,1,4282070108,6,4284172148,3,4279570463,1,4281933892,1,4289963178,2
DATA 4293318097,2,4289963178,1,4293318097,12,4294765526,4,4293318097,5,4294765526,5,4293318097,9,4294765526
DATA 5,4293318097,1,4294765526,1,4293318097,3,4294765526,1,4293318097,1,4282070108,1,4278255624,1
DATA 4283641438,5,4284172148,2,4279570463,1,4280491568,1,4281933892,1,4293318097,1,4294765526,2,4293318097
DATA 1,4289963178,1,4293318097,35,4294765526,2,4293318097,9,4294765526,1,4284172148,1,4278255624,1
DATA 4283641438,5,4284172148,1,4280491568,1,4279174416,1,4280491568,1,4279570463,1,4283641438,1,4284172148
DATA 4,4283641438,1,4284172148,2,4283641438,1,4284172148,10,4284899192,5,4284172148,5,4284899192,2
DATA 4284172148,1,4283641438,4,4284899192,1,4284172148,2,4284899192,4,4284172148,8,4284899192,1,4280491568
DATA 1,4278255624,5,4280491568,1,4281933892,1,4279570463,1,4279174416,1,4280491568,5,4278255624,1
DATA 4279174416,47,4278255624,1,4279174416,1,4279570463,6,4279174416,2,4279570463

' Food particles are a bounded shared pool. No scan/draw work in an empty tank.
SUB FoodSpawn (originX AS SINGLE)
    DIM slotN AS LONG
    IF foodCount >= FOOD_CAP THEN EXIT SUB
    FOR slotN = 1 TO FOOD_CAP
        IF foodLive(slotN) = 0 THEN
            foodX(slotN) = originX + (RND - .5) * 12
            IF foodX(slotN) < 20 THEN foodX(slotN) = 20
            IF foodX(slotN) > SW - 20 THEN foodX(slotN) = SW - 20
            foodY(slotN) = 2 + RND * 5
            foodFall(slotN) = 35 + RND * 23
            foodDrift(slotN) = (RND - .5) * 14
            foodFloor(slotN) = SH - STATUS_H - 11 + RND * 4
            foodSize(slotN) = 2 + INT(RND * 3)
            foodTint(slotN) = INT(RND * 3)
            foodGround(slotN) = 0
            foodLive(slotN) = -1
            foodCount = foodCount + 1
            IF slotN > foodHigh THEN foodHigh = slotN
            EXIT FOR
        END IF
    NEXT
END SUB

SUB FoodAdvance (secs AS SINGLE)
    DIM slotN AS LONG
    FOR slotN = 1 TO foodHigh
        IF foodLive(slotN) AND foodGround(slotN) = 0 THEN
            foodX(slotN) = foodX(slotN) + foodDrift(slotN) * secs
            IF foodX(slotN) < 20 THEN foodX(slotN) = 20: foodDrift(slotN) = ABS(foodDrift(slotN))
            IF foodX(slotN) > SW - 20 THEN foodX(slotN) = SW - 20: foodDrift(slotN) = -ABS(foodDrift(slotN))
            foodY(slotN) = foodY(slotN) + foodFall(slotN) * secs
            IF foodY(slotN) >= foodFloor(slotN) THEN
                foodY(slotN) = foodFloor(slotN)
                foodGround(slotN) = -1
            END IF
        END IF
    NEXT
END SUB

FUNCTION FoodPick& (previous AS LONG, mx AS SINGLE, my AS SINGLE, minY AS SINGLE, maxY AS SINGLE, onlyGround AS LONG)
    DIM slotN AS LONG, bestSlot AS LONG, bestD2 AS SINGLE, dx AS SINGLE, dy AS SINGLE, d2 AS SINGLE
    ' A noticed moving flake may be pursued beyond the initial 30 px notice radius.
    IF previous > 0 AND previous <= foodHigh THEN
        IF foodLive(previous) THEN
            IF (onlyGround = 0 OR foodGround(previous)) AND foodY(previous) >= minY AND foodY(previous) <= maxY THEN
                dx = foodX(previous) - mx: dy = foodY(previous) - my
                IF dx * dx + dy * dy <= FOOD_KEEP2 THEN FoodPick& = previous: EXIT FUNCTION
            END IF
        END IF
    END IF
    bestD2 = FOOD_NOTICE2 + .001
    FOR slotN = 1 TO foodHigh
        IF foodLive(slotN) THEN
            IF (onlyGround = 0 OR foodGround(slotN)) AND foodY(slotN) >= minY AND foodY(slotN) <= maxY THEN
                dx = foodX(slotN) - mx
                IF ABS(dx) <= 30 THEN
                    dy = foodY(slotN) - my
                    IF ABS(dy) <= 30 THEN
                        d2 = dx * dx + dy * dy
                        IF d2 < bestD2 THEN bestD2 = d2: bestSlot = slotN
                    END IF
                END IF
            END IF
        END IF
    NEXT
    FoodPick& = bestSlot
END FUNCTION

SUB FoodSteer (slotN AS LONG, centerX AS SINGLE, centerY AS SINGLE, mouthOffset AS SINGLE, facing AS LONG, maxSpd AS SINGLE, outVX AS SINGLE, outVY AS SINGLE)
    DIM faceGoal AS LONG, dx AS SINGLE, dy AS SINGLE, distance1 AS SINGLE, speed1 AS SINGLE
    faceGoal = facing
    IF ABS(foodX(slotN) - centerX) > 3 THEN faceGoal = SGN(foodX(slotN) - centerX)
    dx = foodX(slotN) - (centerX + faceGoal * mouthOffset)
    dy = foodY(slotN) - centerY
    distance1 = SQR(dx * dx + dy * dy)
    outVX = 0: outVY = 0
    IF distance1 > .01 THEN
        speed1 = distance1 * 5
        IF speed1 > maxSpd THEN speed1 = maxSpd
        outVX = dx / distance1 * speed1
        outVY = dy / distance1 * speed1
    END IF
    ' Add the flake's own motion so a fish can intercept a falling target.
    IF foodGround(slotN) = 0 THEN
        outVX = outVX + foodDrift(slotN)
        outVY = outVY + foodFall(slotN)
    END IF
    distance1 = SQR(outVX * outVX + outVY * outVY)
    IF distance1 > maxSpd THEN
        outVX = outVX * maxSpd / distance1
        outVY = outVY * maxSpd / distance1
    END IF
END SUB

SUB FoodBite (who AS LONG, mx AS SINGLE, my AS SINGLE, biteRadius AS SINGLE)
    DIM slotN AS LONG, otherFish AS LONG, dx AS SINGLE, dy AS SINGLE
    slotN = foodTarget(who)
    IF slotN < 1 OR slotN > foodHigh THEN EXIT SUB
    IF foodLive(slotN) = 0 THEN EXIT SUB
    dx = foodX(slotN) - mx: dy = foodY(slotN) - my
    IF dx * dx + dy * dy <= biteRadius * biteRadius THEN
        foodLive(slotN) = 0: foodGround(slotN) = 0
        foodCount = foodCount - 1
        ' First fish to reach it wins; invalidate all references before reuse.
        FOR otherFish = 1 TO FOOD_CAT_ID
            IF foodTarget(otherFish) = slotN THEN foodTarget(otherFish) = 0
        NEXT
        DO WHILE foodHigh > 0
            IF foodLive(foodHigh) THEN EXIT DO
            foodHigh = foodHigh - 1
        LOOP
    END IF
END SUB

' Hornwort (Ceratophyllum): nested upward-curved parabolas in each radial whorl.
' The main stem has well-separated basal internodes and progressively shorter
' internodes towards the apex. All needles in a whorl share the same origin.
' All geometry is baked once into the eight composite poses.
SUB DrawHornwort (rootX AS SINGLE, rootY AS SINGLE, stemHeight AS SINGLE, stemLean AS SINGLE, tipFlex AS SINGLE, stemDepth AS LONG)
    DIM stemSeg AS LONG, nodeK AS LONG, twigK AS LONG, segK AS LONG
    DIM twigCount AS LONG, drawLayer AS LONG, drawTwig AS LONG, glint AS LONG
    DIM stemQ AS SINGLE, stemX AS SINGLE, stemY AS SINGLE, lastStemX AS SINGLE, lastStemY AS SINGLE
    DIM nodeDist AS SINGLE, nodeGap AS SINGLE, nodeX AS SINGLE, nodeY AS SINGLE
    DIM taper AS SINGLE, reachBase AS SINGLE, riseBase AS SINGLE
    DIM twigAngle AS SINGLE, twigDepth AS SINGLE, twigProj AS SINGLE
    DIM twigReach AS SINGLE, twigRise AS SINGLE, riseLimit AS SINGLE, twigQ AS SINGLE
    DIM twigX AS SINGLE, twigY AS SINGLE, lastTwigX AS SINGLE, lastTwigY AS SINGLE
    DIM forkX AS SINGLE, forkY AS SINGLE, forkMX AS SINGLE, forkMY AS SINGLE, forkOffset AS SINGLE
    DIM shadeR AS LONG, shadeG AS LONG, shadeB AS LONG, shadeA AS LONG
    DIM twigCol AS LONG, tipCol AS LONG, stemCol AS LONG, edgeCol AS LONG
    ' Continuous fixed-root stem with a slight coherent flex and highlight.
    stemCol = _RGB32(25 + stemDepth * 8, 90 + stemDepth * 18, 16 + stemDepth * 4)
    edgeCol = _RGB32(65 + stemDepth * 9, 130 + stemDepth * 20, 26 + stemDepth * 4)
    lastStemX = rootX: lastStemY = rootY
    FOR stemSeg = 1 TO 80
        stemQ = stemSeg / 80!
        stemX = rootX + (stemLean + tipFlex) * stemQ * stemQ + 2.6 * SIN(3 * PI * stemQ + stemDepth * .75) * stemQ * (1 - stemQ)
        stemY = rootY - stemHeight * stemQ
        LINE (lastStemX, lastStemY)-(stemX, stemY), stemCol
        IF stemQ < .85 THEN LINE (lastStemX + 1, lastStemY)-(stemX + 1, stemY), edgeCol
        lastStemX = stemX: lastStemY = stemY
    NEXT
    nodeDist = 13!: nodeK = 0
    DO WHILE nodeDist < stemHeight - 2
        nodeK = nodeK + 1
        stemQ = nodeDist / stemHeight
        nodeX = rootX + (stemLean + tipFlex) * stemQ * stemQ + 2.6 * SIN(3 * PI * stemQ + stemDepth * .75) * stemQ * (1 - stemQ)
        nodeY = rootY - nodeDist
        ' At the base the arcs splay outward; toward the apex their
        ' horizontal reach shrinks while their upward curvature increases.
        taper = .11 + (1 - stemQ) / .12
        IF taper > 1 THEN taper = 1
        reachBase = (38 - 14 * stemQ) * taper
        riseBase = 24 + 27 * stemQ
        twigCount = 12
        IF stemQ > .8 THEN twigCount = 14
        ' Radially spaced leaves; gradual rotation between consecutive whorls.
        ' Project rear-facing leaves first, then brighter foreground leaves.
        FOR drawLayer = 0 TO 1
            FOR twigK = 0 TO twigCount - 1
                twigAngle = 2 * PI * twigK / twigCount + nodeK * .21 + stemDepth * .46
                twigProj = SIN(twigAngle): twigDepth = COS(twigAngle)
                drawTwig = 0
                IF drawLayer = 0 AND twigDepth < 0 THEN drawTwig = -1
                IF drawLayer = 1 AND twigDepth >= 0 THEN drawTwig = -1
                IF drawTwig THEN
                    twigReach = reachBase * twigProj * (.91 + .09 * SIN(nodeK * .71 + twigK * 1.82))
                    twigRise = riseBase * (.85 + .15 * (1 - ABS(twigProj)) + .07 * twigDepth)
                    riseLimit = (stemHeight - nodeDist) * (.79 + .2 * (1 - ABS(twigProj)))
                    IF twigRise > riseLimit THEN twigRise = riseLimit
                    IF twigRise < 1 THEN twigRise = 1
                    glint = INT((twigDepth + 1) * 20) + stemDepth * 6 + INT(5 * SIN(twigK * 2.7 + nodeK * .8))
                    shadeR = 25 + glint
                    shadeG = 90 + 2 * glint + stemDepth * 14
                    shadeB = 18 + glint \ 3
                    shadeA = 210 + INT(35 * (twigDepth + 1) / 2)
                    twigCol = _RGBA32(shadeR, shadeG, shadeB, shadeA)
                    tipCol = _RGBA32(shadeR + 13, shadeG + 24, shadeB + 6, shadeA)
                    ' Parametric parabola: x(t)=x0+reach*t,
                    ' y(t)=y0-rise*(.07*t+.93*t^2), t in [0,1].
                    ' Every leaf of the whorl starts at the same node.
                    lastTwigX = nodeX: lastTwigY = nodeY
                    FOR segK = 1 TO 8
                        twigQ = segK / 8!
                        twigX = nodeX + twigReach * twigQ
                        twigY = nodeY - twigRise * (.07 * twigQ + .93 * twigQ * twigQ)
                        IF segK < 6 THEN
                            LINE (lastTwigX, lastTwigY)-(twigX, twigY), twigCol
                        ELSE
                            LINE (lastTwigX, lastTwigY)-(twigX, twigY), tipCol
                        END IF
                        ' A fine bifurcation near the needle's outer end.
                        ' It follows the main arc rather than crossing the fan.
                        IF segK = 5 THEN
                            forkOffset = (3.5 + 3 * (1 - stemQ)) * taper
                            IF (twigK + nodeK) MOD 2 <> 0 THEN forkOffset = -forkOffset
                            forkMX = nodeX + twigReach * .86 + forkOffset * .7
                            forkMY = nodeY - twigRise * (.07 * .86 + .93 * .86 * .86) * .92
                            forkX = nodeX + twigReach * .99 + forkOffset
                            forkY = nodeY - twigRise * (.07 * .99 + .93 * .99 * .99) * .91
                            LINE (twigX, twigY)-(forkMX, forkMY), tipCol
                            LINE (forkMX, forkMY)-(forkX, forkY), tipCol
                        END IF
                        lastTwigX = twigX: lastTwigY = twigY
                    NEXT
                END IF
            NEXT
        NEXT
        ' Keep distinct, gradually closer whorls throughout the bottom 80%.
        ' The last 20% compresses sharply from 29 px to 3 px.
        IF stemQ < .8 THEN
            nodeGap = 54 - 25 * (stemQ / .8)
        ELSE
            nodeGap = 3 + 26 * ((1 - stemQ) / .2) ^ 2.2
        END IF
        nodeDist = nodeDist + nodeGap
    LOOP
END SUB

SUB BuildInfoPanel (panel AS LONG)
    DIM oldDest AS LONG, oldSource AS LONG, art(1 TO 3) AS LONG
    DIM infoTitle AS LONG, titleW AS LONG, titleH AS LONG, titleX AS LONG
    DIM portraitN AS LONG, runs AS LONG, runIndex AS LONG, runLen AS LONG
    DIM pixelIndex AS LONG, px AS LONG, py AS LONG, repeatN AS LONG
    DIM pixelColor AS _UNSIGNED LONG, txt AS STRING
    oldDest = _DEST: oldSource = _SOURCE
    RESTORE LeosInfoData
    FOR portraitN = 1 TO 3
        art(portraitN) = _NEWIMAGE(64, 64, 32)
        _DEST art(portraitN)
        _DONTBLEND
        CLS , _RGBA32(0, 0, 0, 0)
        READ runs: pixelIndex = 0
        FOR runIndex = 1 TO runs
            READ runLen, pixelColor
            FOR repeatN = 1 TO runLen
                px = pixelIndex MOD 64: py = pixelIndex \ 64
                IF pixelColor <> 0 THEN PSET (px, py), pixelColor
                pixelIndex = pixelIndex + 1
            NEXT
        NEXT
        _BLEND
    NEXT
    panel = _NEWIMAGE(900, 342, 32)
    _DEST panel
    _DONTBLEND
    CLS , _RGBA32(0, 52, 52, 224)
    LINE (0, 0)-(899, 341), _RGB32(105, 210, 210), B
    LINE (1, 1)-(898, 340), _RGB32(0, 75, 75), B
    _BLEND
    _PRINTMODE _KEEPBACKGROUND
    COLOR _RGB32(200, 255, 255)
    txt = "TEN MEGA PRODUCTIONS"
    _PRINTSTRING ((900 - _PRINTWIDTH(txt)) / 2, 8), txt
    ' Rasterize the original font once, then enlarge it 2x in the cached panel.
    txt = "AquaZen - Don't worry. Be a fish."
    titleW = _PRINTWIDTH(txt): titleH = 16
    infoTitle = _NEWIMAGE(titleW, titleH, 32)
    _DEST infoTitle
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    _BLEND
    COLOR _RGB32(255, 255, 255)
    _PRINTMODE _KEEPBACKGROUND
    _PRINTSTRING (0, 0), txt
    _DEST panel
    titleX = (900 - titleW * 2) / 2
    _PUTIMAGE (titleX, 25)-(titleX + titleW * 2 - 1, 25 + titleH * 2 - 1), infoTitle
    _FREEIMAGE infoTitle

    _PUTIMAGE (32, 68)-(93, 129), art(1)
    _PUTIMAGE (806, 126)-(867, 187), art(2)
    _PUTIMAGE (32, 184)-(93, 245), art(3)
    COLOR _RGB32(200, 255, 255)
    _PRINTSTRING (114, 79), "J. Dabrowski - Creator / Junior Programmer"
    txt = "ChatGPT - Lead Programmer"
    _PRINTSTRING (786 - _PRINTWIDTH(txt), 137), txt
    _PRINTSTRING (114, 195), "Leos - Spiritual Leader"
    COLOR _RGB32(255, 255, 255)
    _PRINTSTRING (114, 101), "Physicist who loves making simple games."
    txt = "AI who also loves making 10 MB EXE games."
    _PRINTSTRING (786 - _PRINTWIDTH(txt), 159), txt
    _PRINTSTRING (114, 217), "Sleeping, eating and hunting, too."

    LINE (32, 253)-(867, 253), _RGB32(90, 185, 185)
    txt = "Created in QB64PE | Music: Suno.ai | Poznan, dec2026 | drbaton@gmail.com"
    _PRINTSTRING ((900 - _PRINTWIDTH(txt)) / 2, 262), txt
    COLOR _RGB32(200, 255, 255)
    txt = "AI POWERED, HUMAN BRAINED"
    _PRINTSTRING ((900 - _PRINTWIDTH(txt)) / 2, 285), txt
    COLOR _RGB32(255, 255, 255)
    txt = "I / ESC - CLOSE"
    _PRINTSTRING ((900 - _PRINTWIDTH(txt)) / 2, 316), txt
    _SOURCE oldSource
    _DEST oldDest
    FOR portraitN = 1 TO 3
        _FREEIMAGE art(portraitN)
    NEXT
END SUB

FUNCTION AudioStatus$ (musicH AS LONG, sfxH AS LONG, muted AS LONG, musicLevel AS LONG, sfxLevel AS LONG)
    DIM mText AS STRING, fxText AS STRING
    IF musicH <= 0 THEN
        mText = "ERR"
    ELSEIF muted THEN
        mText = "MUTE"
    ELSE
        mText = LTRIM$(STR$(musicLevel)) + "%"
    END IF
    IF sfxH <= 0 THEN
        fxText = "ERR"
    ELSEIF muted THEN
        fxText = "MUTE"
    ELSE
        fxText = LTRIM$(STR$(sfxLevel)) + "%"
    END IF
    AudioStatus$ = "(M:" + mText + ", SFX:" + fxText + ")"
END FUNCTION

SUB CleanGlass (img AS LONG, x0 AS LONG, y0 AS LONG, x1 AS LONG, y1 AS LONG)
    DIM oldDst AS LONG, dist AS SINGLE, q AS SINGLE, xx AS SINGLE, yy AS SINGLE
    DIM ni AS LONG, steps AS LONG
    oldDst = _DEST
    _DEST img
    _DONTBLEND
    dist = SQR((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
    IF dist = 0 THEN
        Oval CSNG(x0), CSNG(y0), CSNG(CLEAN_RADIUS), CSNG(CLEAN_RADIUS), _RGBA32(0, 0, 0, 0)
    ELSE
        steps = 1 + INT(dist / 8)
        FOR ni = 0 TO steps
            q = ni / steps
            xx = x0 + (x1 - x0) * q: yy = y0 + (y1 - y0) * q
            Oval xx, yy, CSNG(CLEAN_RADIUS), CSNG(CLEAN_RADIUS), _RGBA32(0, 0, 0, 0)
        NEXT
    END IF
    _BLEND
    _DEST oldDst
END SUB

' Decompose overlapping colony bounding boxes into disjoint rectangles.
' Called only after growth or a completed cleaning stroke, not every frame.
SUB BuildGlassRegions (minX() AS LONG, minY() AS LONG, maxX() AS LONG, maxY() AS LONG, rx1() AS LONG, ry1() AS LONG, rx2() AS LONG, ry2() AS LONG, regionCount AS LONG)
    DIM edges(1 TO 2 * ALGAE_N) AS LONG
    DIM intervalL(1 TO ALGAE_N) AS LONG, intervalR(1 TO ALGAE_N) AS LONG
    DIM edgeCount AS LONG, intervalCount AS LONG, edgeIndex AS LONG
    DIM n AS LONG, m AS LONG, p AS LONG, tempL AS LONG, tempR AS LONG
    DIM bandTop AS LONG, bandBottom AS LONG, mergedL AS LONG, mergedR AS LONG
    regionCount = 0: edgeCount = 0
    FOR n = 1 TO ALGAE_N
        IF minX(n) <= maxX(n) AND minY(n) <= maxY(n) THEN
            edgeCount = edgeCount + 1: edges(edgeCount) = minY(n)
            edgeCount = edgeCount + 1: edges(edgeCount) = maxY(n) + 1
        END IF
    NEXT
    IF edgeCount = 0 THEN EXIT SUB
    ' Sort y boundaries.
    FOR n = 2 TO edgeCount
        tempL = edges(n): m = n - 1
        DO WHILE m >= 1
            IF edges(m) <= tempL THEN EXIT DO
            edges(m + 1) = edges(m): m = m - 1
        LOOP
        edges(m + 1) = tempL
    NEXT
    FOR edgeIndex = 1 TO edgeCount - 1
        bandTop = edges(edgeIndex): bandBottom = edges(edgeIndex + 1) - 1
        IF bandTop <= bandBottom THEN
            intervalCount = 0
            FOR n = 1 TO ALGAE_N
                IF minX(n) <= maxX(n) AND minY(n) <= bandTop AND maxY(n) >= bandBottom THEN
                    intervalCount = intervalCount + 1
                    intervalL(intervalCount) = minX(n): intervalR(intervalCount) = maxX(n)
                END IF
            NEXT
            IF intervalCount > 0 THEN
                ' Sort the x intervals in this band, retaining their endpoints.
                FOR n = 2 TO intervalCount
                    tempL = intervalL(n): tempR = intervalR(n): m = n - 1
                    DO WHILE m >= 1
                        IF intervalL(m) <= tempL THEN EXIT DO
                        intervalL(m + 1) = intervalL(m): intervalR(m + 1) = intervalR(m)
                        m = m - 1
                    LOOP
                    intervalL(m + 1) = tempL: intervalR(m + 1) = tempR
                NEXT
                mergedL = intervalL(1): mergedR = intervalR(1)
                FOR p = 2 TO intervalCount
                    IF intervalL(p) <= mergedR + 1 THEN
                        IF intervalR(p) > mergedR THEN mergedR = intervalR(p)
                    ELSE
                        regionCount = regionCount + 1
                        rx1(regionCount) = mergedL: rx2(regionCount) = mergedR
                        ry1(regionCount) = bandTop: ry2(regionCount) = bandBottom
                        mergedL = intervalL(p): mergedR = intervalR(p)
                    END IF
                NEXT
                regionCount = regionCount + 1
                rx1(regionCount) = mergedL: rx2(regionCount) = mergedR
                ry1(regionCount) = bandTop: ry2(regionCount) = bandBottom
            END IF
        END IF
    NEXT
END SUB

SUB RefreshGlassBounds (img AS LONG, minX AS LONG, minY AS LONG, maxX AS LONG, maxY AS LONG)
    DIM oldSrc AS LONG, xx AS LONG, yy AS LONG, hit AS LONG
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    IF maxX < minX OR maxY < minY THEN EXIT SUB
    oldSrc = _SOURCE
    _SOURCE img
    hit = 0
    FOR yy = minY TO maxY
        FOR xx = minX TO maxX
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN y1 = yy: EXIT FOR
    NEXT
    IF hit = 0 THEN
        minX = 1: maxX = 0: minY = 1: maxY = 0
        _SOURCE oldSrc
        EXIT SUB
    END IF
    hit = 0
    FOR yy = maxY TO y1 STEP -1
        FOR xx = minX TO maxX
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN y2 = yy: EXIT FOR
    NEXT
    hit = 0
    FOR xx = minX TO maxX
        FOR yy = y1 TO y2
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN x1 = xx: EXIT FOR
    NEXT
    hit = 0
    FOR xx = maxX TO x1 STEP -1
        FOR yy = y1 TO y2
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN x2 = xx: EXIT FOR
    NEXT
    minX = x1: minY = y1: maxX = x2: maxY = y2
    _SOURCE oldSrc
END SUB

SUB TrimAlpha (img AS LONG, cropX AS LONG, cropY AS LONG, beforePixels AS _INTEGER64, afterPixels AS _INTEGER64)
    DIM oldSrc AS LONG, oldDst AS LONG, newImg AS LONG
    DIM ww AS LONG, hh AS LONG, xx AS LONG, yy AS LONG
    DIM x1 AS LONG, x2 AS LONG, y1 AS LONG, y2 AS LONG, hit AS LONG
    DIM newW AS LONG, newH AS LONG
    cropX = 0: cropY = 0
    IF img = 0 THEN EXIT SUB
    ww = _WIDTH(img): hh = _HEIGHT(img)
    beforePixels = beforePixels + CLNG(ww) * CLNG(hh)
    oldSrc = _SOURCE: oldDst = _DEST
    _SOURCE img
    ' Find first and last occupied rows. Exit each scan at the first pixel.
    hit = 0
    FOR yy = 0 TO hh - 1
        FOR xx = 0 TO ww - 1
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN y1 = yy: EXIT FOR
    NEXT
    IF hit = 0 THEN
        _SOURCE oldSrc
        afterPixels = afterPixels + CLNG(ww) * CLNG(hh)
        EXIT SUB
    END IF
    hit = 0
    FOR yy = hh - 1 TO y1 STEP -1
        FOR xx = 0 TO ww - 1
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN y2 = yy: EXIT FOR
    NEXT
    hit = 0
    FOR xx = 0 TO ww - 1
        FOR yy = y1 TO y2
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN x1 = xx: EXIT FOR
    NEXT
    hit = 0
    FOR xx = ww - 1 TO x1 STEP -1
        FOR yy = y1 TO y2
            IF _ALPHA32(POINT(xx, yy)) > 0 THEN hit = -1: EXIT FOR
        NEXT
        IF hit THEN x2 = xx: EXIT FOR
    NEXT
    _SOURCE oldSrc
    newW = x2 - x1 + 1: newH = y2 - y1 + 1
    IF newW = ww AND newH = hh THEN
        afterPixels = afterPixels + CLNG(ww) * CLNG(hh)
        EXIT SUB
    END IF
    newImg = _NEWIMAGE(newW, newH, 32)
    _DEST newImg
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    _PUTIMAGE (0, 0)-(newW - 1, newH - 1), img, newImg, (x1, y1)-(x2, y2)
    _BLEND
    _DEST oldDst
    _SOURCE oldSrc
    _FREEIMAGE img
    img = newImg
    cropX = x1: cropY = y1
    afterPixels = afterPixels + CLNG(newW) * CLNG(newH)
END SUB

SUB LoadingScreen (pct AS SINGLE, message AS STRING)
    DIM oldDest AS LONG, barW AS LONG, txt AS STRING
    DIM nowTime AS DOUBLE, sinceDraw AS DOUBLE
    STATIC titleImg AS LONG
    STATIC lastDraw AS DOUBLE
    ' Do not present hundreds of intermediate frames. No artificial delay.
    nowTime = TIMER(.001)
    sinceDraw = nowTime - lastDraw
    IF sinceDraw < 0 THEN sinceDraw = sinceDraw + 86400
    IF titleImg <> 0 AND pct < 100 AND sinceDraw < .04 THEN EXIT SUB
    oldDest = _DEST
    IF titleImg = 0 THEN
        titleImg = _NEWIMAGE(56, 16, 32)
        _DEST titleImg
        CLS , _RGB32(0, 0, 0)
        COLOR _RGB32(255, 255, 255)
        _PRINTSTRING (0, 0), "AquaZen"
    END IF
    _DEST 0
    CLS , _RGB32(0, 0, 0)
    _PUTIMAGE (556, 270)-(723, 317), titleImg
    COLOR _RGB32(230, 230, 230)
    _PRINTMODE _KEEPBACKGROUND
    txt = message + "  " + LTRIM$(STR$(INT(pct))) + "%"
    _PRINTSTRING ((SW - _PRINTWIDTH(txt)) / 2, 373), txt
    LINE (400, 400)-(879, 411), _RGB32(36, 36, 36), BF
    barW = INT(480 * pct / 100)
    IF barW > 480 THEN barW = 480
    IF barW > 0 THEN LINE (400, 400)-(399 + barW, 411), _RGB32(70, 190, 195), BF
    _DISPLAY
    lastDraw = TIMER(.001)
    IF pct >= 100 THEN _FREEIMAGE titleImg: titleImg = 0
    _DEST oldDest
END SUB

' Acceleration plus linear and quadratic hydrodynamic drag, independent of FPS.
SUB SwimForce (vx AS SINGLE, vy AS SINGLE, ix AS SINGLE, iy AS SINGLE, accel AS SINGLE, secs AS SINGLE)
    DIM mag AS SINGLE, speed AS SINGLE, damping AS SINGLE
    DIM ax AS SINGLE, ay AS SINGLE
    mag = SQR(ix * ix + iy * iy)
    IF mag > 0 THEN
        ax = accel * ix / mag: ay = accel * iy / mag
    END IF
    speed = SQR(vx * vx + vy * vy)
    damping = 1 + (1.1 + .014 * speed) * secs
    vx = (vx + ax * secs) / damping
    vy = (vy + ay * secs) / damping
    IF ABS(vx) < .1 THEN vx = 0
    IF ABS(vy) < .1 THEN vy = 0
END SUB

SUB AngelForce (vx AS SINGLE, vy AS SINGLE, ix AS SINGLE, iy AS SINGLE, secs AS SINGLE)
    DIM mag AS SINGLE, speed AS SINGLE, damp AS SINGLE, ax AS SINGLE, ay AS SINGLE
    mag = SQR(ix * ix + iy * iy)
    IF mag > 0 THEN
        ax = 34 * ix / mag: ay = 34 * iy / mag
    END IF
    speed = SQR(vx * vx + vy * vy)
    damp = 1 + (.55 + .012 * speed) * secs
    vx = (vx + ax * secs) / damp
    vy = (vy + ay * secs) / damp
    IF ABS(vx) < .1 THEN vx = 0
    IF ABS(vy) < .1 THEN vy = 0
END SUB

SUB BoundFish (xx AS SINGLE, yy AS SINGLE, vx AS SINGLE, vy AS SINGLE, xmin AS SINGLE, xmax AS SINGLE, ymin AS SINGLE, ymax AS SINGLE)
    IF xx < xmin THEN
        xx = xmin
        IF vx < 0 THEN vx = 0
    END IF
    IF xx > xmax THEN
        xx = xmax
        IF vx > 0 THEN vx = 0
    END IF
    IF yy < ymin THEN
        yy = ymin
        IF vy < 0 THEN vy = 0
    END IF
    IF yy > ymax THEN
        yy = ymax
        IF vy > 0 THEN vy = 0
    END IF
END SUB

SUB UpdateFacing (facing AS LONG, turnTimer AS SINGLE, desired AS LONG, secs AS SINGLE)
    IF turnTimer < TURN_TIME THEN
        turnTimer = turnTimer + secs
        IF turnTimer >= TURN_TIME THEN facing = -facing: turnTimer = 1
    ELSEIF desired <> facing THEN
        turnTimer = 0
    END IF
END SUB

FUNCTION SwimFrame& (facing AS LONG, turnTimer AS SINGLE, swimTick AS LONG, nFrames AS LONG)
    DIM idx AS LONG
    IF turnTimer < TURN_TIME THEN
        idx = INT(turnTimer / (TURN_TIME / 4))
        IF idx > 3 THEN idx = 3
        IF facing = 1 THEN idx = 3 - idx
        SwimFrame& = 2 * nFrames + idx
    ELSE
        IF facing = 1 THEN
            SwimFrame& = swimTick + nFrames
        ELSE
            SwimFrame& = swimTick
        END IF
    END IF
END FUNCTION

SUB MirrorFish (srcImg AS LONG, dstImg AS LONG)
    DIM oldSrc AS LONG, oldDst AS LONG, xx AS LONG, yy AS LONG, ww AS LONG
    oldSrc = _SOURCE: oldDst = _DEST
    _SOURCE srcImg: _DEST dstImg
    _DONTBLEND
    ww = _WIDTH(srcImg)
    FOR yy = 0 TO _HEIGHT(srcImg) - 1
        FOR xx = 0 TO ww - 1
            PSET (ww - 1 - xx, yy), POINT(xx, yy)
        NEXT
    NEXT
    _BLEND
    _SOURCE oldSrc: _DEST oldDst
END SUB

' Guppy: a slim, sculpted metallic body and a broad animated delta tail.
' Each variety has its own dark/bright palette and pigment pattern.
SUB DrawGuppy (kind AS LONG, sx AS SINGLE, phase AS SINGLE)
    DIM xx AS LONG, yy AS LONG, ww AS LONG, hh AS LONG
    DIM px AS SINGLE, py AS SINGLE, q AS SINGLE, z AS SINGLE, tailY AS SINGLE
    DIM halfFin AS SINGLE, ray AS SINGLE, spot AS SINGLE, shade AS SINGLE
    DIM topY AS SINGLE, botY AS SINGLE, midY AS SINGLE, bodyHalf AS SINGLE
    DIM redP AS SINGLE, greenP AS SINGLE, blueP AS SINGLE
    DIM redH AS SINGLE, greenH AS SINGLE, blueH AS SINGLE
    DIM redD AS SINGLE, greenD AS SINGLE, blueD AS SINGLE
    DIM rr AS SINGLE, gg AS SINGLE, bb AS SINGLE, tint AS SINGLE
    DIM maxTail AS SINGLE, fanQ AS SINGLE, edgeWave AS SINGLE, ex AS SINGLE, ey AS SINGLE
    DIM cc AS _UNSIGNED LONG, vel AS SINGLE, pigment AS SINGLE, lightMix AS SINGLE
    DIM bodyBend AS SINGLE, shine AS SINGLE, gillDist AS SINGLE, finMix AS SINGLE
    SELECT CASE kind
        CASE 1
            redP = 238: greenP = 57: blueP = 61
            redH = 255: greenH = 155: blueH = 101
            redD = 95: greenD = 20: blueD = 36
        CASE 2
            redP = 45: greenP = 141: blueP = 232
            redH = 137: greenH = 235: blueH = 252
            redD = 25: greenD = 52: blueD = 115
        CASE 3
            redP = 238: greenP = 207: blueP = 51
            redH = 255: greenH = 245: blueH = 149
            redD = 83: greenD = 71: blueD = 37
        CASE 4
            redP = 242: greenP = 115: blueP = 39
            redH = 255: greenH = 192: blueH = 104
            redD = 126: greenD = 44: blueD = 26
    END SELECT
    ww = _WIDTH(_DEST): hh = _HEIGHT(_DEST)
    vel = SIN(phase)
    FOR yy = 0 TO hh - 1
        py = yy * 48! / hh - 24
        FOR xx = 0 TO ww - 1
            px = (xx * 116! / ww - 58) / sx
            cc = 0
            ' Flowing delta tail: a narrow root, a broad rounded trailing edge,
            ' fin rays radiating from the root and a slightly rippled rim.
            IF px >= 7 AND px <= 48 THEN
                q = (px - 7) / 41
                tailY = 3.2 * SIN(phase - 2.8 * q) * q + .8 * vel
                z = py - tailY
                halfFin = 1.55 + 21.3 * q ^ .86
                IF ABS(z) <= halfFin THEN
                    fanQ = z / halfFin
                    edgeWave = COS(fanQ * 16 + phase * .6)
                    maxTail = 46 - 6.2 * fanQ * fanQ + .8 * edgeWave + 1.5 * vel
                    IF px < maxTail THEN
                        ray = (.5 + .5 * COS(fanQ * 46 + 2.4 * q + .8 * SIN(q * 7))) ^ 9
                        spot = SIN(px * .43 + SIN(z * .6) * 1.4) + COS(z * .68 - px * .18 + kind)
                        pigment = 0
                        IF kind = 2 THEN spot = COS(fanQ * 26 + 3.8 * SIN(q * 8)) + SIN(px * .55)
                        IF kind = 4 THEN spot = COS(fanQ * 17 + q * 8) + .4 * SIN(z * .9)
                        IF spot > .55 THEN pigment = (spot - .55) * .46
                        IF pigment > .66 THEN pigment = .66
                        lightMix = .12 + .25 * ray + .24 * q
                        IF kind = 4 THEN lightMix = lightMix + .10 * (1 - q)
                        rr = redP * (1 - lightMix) + redH * lightMix
                        gg = greenP * (1 - lightMix) + greenH * lightMix
                        bb = blueP * (1 - lightMix) + blueH * lightMix
                        rr = rr * (1 - pigment) + redD * pigment
                        gg = gg * (1 - pigment) + greenD * pigment
                        bb = bb * (1 - pigment) + blueD * pigment
                        shade = .76 + .22 * SIN(q * 1.8)
                        IF maxTail - px < 1.1 THEN shade = shade * .74
                        IF halfFin - ABS(z) < .7 THEN shade = shade * .82
                        cc = _RGBA32(rr * shade, gg * shade, bb * shade, 182 + 54 * ray)
                    END IF
                END IF
            END IF
            ' Sweep-back dorsal fin and small anal fin.
            IF px >= -19 AND px <= 22 THEN
                q = (px + 19) / 41
                halfFin = 11 * ABS(SIN(q * PI)) ^ .9 * (.66 + .75 * q)
                topY = -3 - halfFin + 1.4 * vel * q
                IF py < -3 AND py > topY THEN
                    finMix = (-3 - py) / (-3 - topY)
                    ray = (.5 + .5 * COS(px * 1.9 + py * .65 + finMix * vel)) ^ 8
                    cc = _RGBA32(redP * (.75 + .2 * ray), greenP * (.75 + .2 * ray), blueP * (.75 + .2 * ray), 134 + 75 * ray)
                END IF
            END IF
            IF px >= -12 AND px <= 13 THEN
                q = (px + 12) / 25
                halfFin = 6.4 * ABS(SIN(q * PI)) ^ .84
                IF py > 3 AND py < 3 + halfFin THEN cc = _RGBA32(157, 191, 197, 100 + 47 * COS(px * 1.6 - py * .4) ^ 2)
            END IF
            ' Rounded head, arched back, pearly belly and narrow moving peduncle.
            IF px >= -37 AND px <= 16 THEN
                q = (px + 37) / 53
                bodyHalf = ABS(SIN(q * PI)) ^ .59
                bodyBend = 1.15 * SIN(phase - 2.4 * q) * q * q
                topY = -9 * bodyHalf * (1.15 - .67 * q) + bodyBend
                botY = 9.5 * bodyHalf * (1.15 - .76 * q) + bodyBend
                IF py >= topY AND py <= botY THEN
                    midY = (py - topY) / (botY - topY + .001)
                    shine = EXP(-((midY - .44) / .23) ^ 2)
                    shade = .56 + .34 * SIN(midY * 2.8) + .10 * shine
                    spot = SIN(px * 3.3 + py * 1.4) * COS(py * 2.8)
                    tint = .10 + .62 * q * q + .14 * (1 - midY)
                    rr = (172 * (1 - tint) + redP * tint) * shade + 4 * spot
                    gg = (195 * (1 - tint) + greenP * tint) * shade + 4 * spot
                    bb = (201 * (1 - tint) + blueP * tint) * shade + 4 * spot
                    ' Small iridescent flank patches rather than a neon stripe.
                    lightMix = .34 * shine * (1 - ABS(SIN(px * .52 + py * .3)))
                    rr = rr * (1 - lightMix) + redH * lightMix
                    gg = gg * (1 - lightMix) + greenH * lightMix
                    bb = bb * (1 - lightMix) + blueH * lightMix
                    IF midY > .69 THEN
                        lightMix = .25 * (midY - .69) / .31
                        rr = rr * (1 - lightMix) + 218 * lightMix
                        gg = gg * (1 - lightMix) + 224 * lightMix
                        bb = bb * (1 - lightMix) + 221 * lightMix
                    END IF
                    gillDist = ABS(px - (-21.7 + .13 * py + .045 * py * py))
                    IF gillDist < .95 AND ABS(py) < 6.7 THEN
                        shade = .72 + .28 * gillDist / .95
                        rr = rr * shade: gg = gg * shade: bb = bb * shade
                    END IF
                    cc = _RGB32(rr, gg, bb)
                END IF
            END IF
            ' Small moving, translucent pectoral fin, preserving body opacity.
            IF px >= -21 AND px <= -4 THEN
                q = (px + 21) / 17
                IF ABS(py - (2 + 7 * q + vel * q)) < 1.75 * SIN(q * PI) THEN
                    IF _ALPHA32(cc) = 255 THEN
                        cc = _RGB32(_RED32(cc) * .7 + 173 * .3, _GREEN32(cc) * .7 + 196 * .3, _BLUE32(cc) * .7 + 202 * .3)
                    ELSE
                        cc = _RGBA32(162, 193, 200, 125)
                    END IF
                END IF
            END IF
            ' Eye with a warm ring and a sharp catchlight.
            ex = px + 29: ey = py + 1.6
            IF ex * ex + ey * ey < 7 THEN cc = _RGB32(181, 169, 130)
            IF ex * ex + ey * ey < 4.5 THEN cc = _RGB32(14, 23, 28)
            IF (ex + .65) ^ 2 + (ey + .65) ^ 2 < .57 THEN cc = _RGB32(246, 254, 253)
            IF px < -33.2 AND px > -36.1 AND ABS(py - .65) < .37 THEN cc = _RGB32(74, 90, 92)
            IF cc <> 0 THEN PSET (xx, yy), cc
        NEXT
    NEXT
END SUB

' Silver angelfish: a deep compressed body, sculpted swept fins and natural
' continuous charcoal bars. Thin fin rays and long trailing pelvic filaments.
SUB DrawAngel (kind AS LONG, sx AS SINGLE, phase AS SINGLE)
    DIM xx AS LONG, yy AS LONG, ww AS LONG, hh AS LONG
    DIM px AS SINGLE, py AS SINGLE, q AS SINGLE, z AS SINGLE, lim AS SINGLE
    DIM bodyHalf AS SINGLE, topY AS SINGLE, botY AS SINGLE, my AS SINGLE
    DIM shade AS SINGLE, tex AS SINGLE, barMix AS SINGLE
    DIM ray AS SINGLE, finLeft AS SINGLE, finRight AS SINGLE, finSweep AS SINGLE, finMix AS SINGLE
    DIM finX AS SINGLE, tailY AS SINGLE, tintR AS SINGLE, tintB AS SINGLE
    DIM ex AS SINGLE, ey AS SINGLE, rr AS SINGLE, wave AS SINGLE
    DIM redC AS SINGLE, greenC AS SINGLE, blueC AS SINGLE, pearly AS SINGLE
    DIM gillDist AS SINGLE, lightMix AS SINGLE
    DIM cc AS _UNSIGNED LONG
    ww = _WIDTH(_DEST): hh = _HEIGHT(_DEST)
    wave = SIN(phase)
    tintR = 201 + 13 * (kind - 1)
    tintB = 218 - 9 * (kind - 1)
    FOR yy = 0 TO hh - 1
        py = yy * 148! / hh - 74
        FOR xx = 0 TO ww - 1
            px = (xx * 104! / ww - 52) / sx
            cc = 0
            ' Delicate, subtly barred caudal fin with a rounded fan.
            IF px >= 17 AND px <= 45 THEN
                q = (px - 17) / 28
                tailY = 3.1 * SIN(phase - 2.4 * q) * q
                z = py - tailY
                lim = 2.6 + 17.3 * SIN(q * 1.41)
                IF ABS(z) <= lim AND px < 44.2 - 3.3 * (z / lim) ^ 2 + .9 * wave THEN
                    ray = (.5 + .5 * COS((z / lim) * 47 + 2 * q)) ^ 8
                    shade = .62 + .28 * ray + .05 * SIN(z * .32)
                    IF ABS(px - (28 + .15 * z)) < 2.2 THEN shade = shade * .67
                    cc = _RGBA32(tintR * shade, 204 * shade, tintB * shade, 105 + 91 * ray)
                END IF
            END IF
            ' Long swept dorsal fin: the apex lies over the far tail edge,
            ' not vertically above the body. Leading and trailing curves
            ' converge into a narrow, animated point.
            IF py <= -6 AND py >= -69 THEN
                q = (-py - 6) / 63
                finSweep = 2.5 * SIN(phase - 2.4 * q) * q * q
                finLeft = -24 + 68 * q ^ .95 + finSweep
                finRight = 22 + 22 * q ^ 2.4 + finSweep
                IF px >= finLeft AND px <= finRight THEN
                    finMix = (px - finLeft) / (finRight - finLeft + .001)
                    ray = (.5 + .5 * COS(finMix * 43 + 3.6 * q + 1.3 * SIN(q * 7))) ^ 9
                    shade = .66 + .24 * ray + .08 * (1 - q)
                    ' The dark leading ray continues toward the long pointed tip.
                    barMix = .76 * EXP(-((finMix - .14) / .16) ^ 2)
                    z = AngelBar!(px, py, kind) * (1 - q) * .65
                    IF z > barMix THEN barMix = z
                    shade = shade * (1 - .66 * barMix)
                    IF px - finLeft < .65 THEN shade = shade * .85
                    cc = _RGBA32(tintR * shade, 203 * shade, tintB * shade, 120 + 78 * ray + 28 * barMix)
                END IF
            END IF
            ' Long anal fin curves backwards to a separate trailing tip.
            IF py >= 6 AND py <= 66 THEN
                q = (py - 6) / 60
                finSweep = 2.3 * SIN(phase - 2.7 * q + .7) * q * q
                finLeft = -21 + 54 * q ^ .97 + finSweep
                finRight = 23 + 10 * q ^ 2.1 + finSweep
                IF px >= finLeft AND px <= finRight THEN
                    finMix = (px - finLeft) / (finRight - finLeft + .001)
                    ray = (.5 + .5 * COS(finMix * 39 + 4.1 * q - 1.2 * SIN(q * 7))) ^ 9
                    shade = .63 + .27 * ray + .08 * (1 - q)
                    barMix = .79 * EXP(-((finMix - .18) / .17) ^ 2)
                    z = AngelBar!(px, py, kind) * (1 - q) * .7
                    IF z > barMix THEN barMix = z
                    shade = shade * (1 - .68 * barMix)
                    IF px - finLeft < .65 THEN shade = shade * .84
                    cc = _RGBA32(tintR * shade, 201 * shade, tintB * shade, 120 + 76 * ray + 29 * barMix)
                END IF
            END IF
            ' Thick diamond-shaped body with a distinct snout and tapered tail root.
            IF px >= -36 AND px <= 24 THEN
                q = (px + 36) / 60
                bodyHalf = ABS(SIN(q * PI)) ^ .8
                topY = -30 * bodyHalf * (1.22 - .52 * q)
                botY = 30.5 * bodyHalf * (1.14 - .45 * q)
                IF py >= topY AND py <= botY THEN
                    my = (py - topY) / (botY - topY + .001)
                    pearly = EXP(-((my - .43) / .26) ^ 2)
                    shade = .54 + .36 * SIN(my * 2.75) + .1 * pearly
                    tex = SIN(px * 2.5 + py * 1.18) * COS(py * 2.55)
                    barMix = AngelBar!(px, py, kind)
                    redC = (tintR * shade + 4 * tex) * (1 - .84 * barMix) + 31 * .84 * barMix
                    greenC = (210 * shade + 4 * tex) * (1 - .84 * barMix) + 38 * .84 * barMix
                    blueC = (tintB * shade + 4 * tex) * (1 - .84 * barMix) + 42 * .84 * barMix
                    ' Restrained bronze crown and violet-blue pearlescence.
                    lightMix = .15 * EXP(-((px + 17) / 13) ^ 2) * (1 - my) * (1 - barMix)
                    redC = redC * (1 - lightMix) + 218 * lightMix
                    greenC = greenC * (1 - lightMix) + 177 * lightMix
                    blueC = blueC * (1 - lightMix) + 132 * lightMix
                    lightMix = .14 * pearly * (1 - barMix)
                    redC = redC * (1 - lightMix) + 204 * lightMix
                    greenC = greenC * (1 - lightMix) + 230 * lightMix
                    blueC = blueC * (1 - lightMix) + 239 * lightMix
                    ' Curved operculum, clearer head anatomy.
                    gillDist = ABS(px - (-17.5 + .14 * py + .016 * py * py))
                    IF gillDist < 1.2 AND ABS(py) < 14 THEN
                        shade = .73 + .27 * gillDist / 1.2
                        redC = redC * shade: greenC = greenC * shade: blueC = blueC * shade
                    END IF
                    cc = _RGB32(redC, greenC, blueC)
                END IF
            END IF
            ' Pectoral fin laid over the body without punching transparent holes.
            IF px >= -21 AND px <= 8 THEN
                q = (px + 21) / 29
                IF ABS(py - (3 + 9 * q + 1.6 * wave * q)) < 3.2 * SIN(q * PI) THEN
                    ray = .22 + .15 * COS(px * 1.35 - py * .4) ^ 2
                    IF _ALPHA32(cc) = 255 THEN
                        cc = _RGB32(_RED32(cc) * (1 - ray) + 190 * ray, _GREEN32(cc) * (1 - ray) + 205 * ray, _BLUE32(cc) * (1 - ray) + 210 * ray)
                    ELSE
                        cc = _RGBA32(167, 193, 201, 140)
                    END IF
                END IF
            END IF
            ' Two long, fine ventral filaments ripple gently in the water.
            IF py >= 22 AND py <= 69 THEN
                q = (py - 22) / 47
                finX = -16 + 17 * q ^ 1.45 + 3.3 * SIN(phase - q * 3.2) * q
                IF ABS(px - finX) < 1.15 - .6 * q THEN cc = _RGBA32(201, 214, 216, 226 - 65 * q)
                IF q < .94 THEN
                    finX = -8 + 26 * q ^ 1.5 + 3.6 * SIN(phase - q * 3.2 + .75) * q
                    IF ABS(px - finX) < 1 - .5 * q THEN cc = _RGBA32(165, 186, 194, 187 - 42 * q)
                END IF
            END IF
            ' Reddish iris, black pupil and specular highlight.
            ex = px + 26: ey = py + 4.2
            rr = ex * ex + ey * ey
            IF rr < 14.5 THEN cc = _RGB32(205, 170, 104)
            IF rr < 11.6 THEN cc = _RGB32(185, 87, 52)
            IF rr < 7.6 THEN cc = _RGB32(15, 23, 28)
            IF (ex + .8) ^ 2 + (ey + .85) ^ 2 < 1.15 THEN cc = _RGB32(245, 253, 250)
            IF px < -32.3 AND px > -35 AND ABS(py - .8) < .48 THEN cc = _RGB32(73, 83, 87)
            IF cc <> 0 THEN PSET (xx, yy), cc
        NEXT
    NEXT
END SUB

' Soft-edged continuous bars across the body and fins, with individual variation.
FUNCTION AngelBar! (px AS SINGLE, py AS SINGLE, kind AS LONG)
    DIM barD AS SINGLE, v AS SINGLE, best AS SINGLE, drift AS SINGLE
    drift = (kind - 1) * 1.1
    barD = ABS(px - (-24 + .115 * py + .0009 * py * py))
    v = (2.65 - barD) / 1.05
    IF v > best THEN best = v
    barD = ABS(px - (-3 + drift + .19 * py - .0013 * py * py))
    v = (3.4 - barD) / 1.2
    IF v > best THEN best = v
    barD = ABS(px - (15 + drift + .115 * py - .0006 * py * py))
    v = (2.35 - barD) / .9
    IF v > best THEN best = v
    IF best > 1 THEN best = 1
    IF best < 0 THEN best = 0
    AngelBar! = best * best * (3 - 2 * best)
END FUNCTION

SUB Oval (x AS SINGLE, y AS SINGLE, rx AS SINGLE, ry AS SINGLE, col AS LONG)
    DIM yy AS LONG, w AS SINGLE
    IF ry < 1 THEN ry = 1
    FOR yy = -INT(ry) TO INT(ry)
        w = rx * SQR(1 - (yy / ry) ^ 2)
        LINE (x - w, y + yy)-(x + w, y + yy), col
    NEXT
END SUB

SUB Ribbon (x AS SINGLE, h AS SINGLE, w AS SINGLE, spread AS SINGLE, ang AS SINGLE, col AS LONG)
    DIM yy AS LONG, q AS SINGLE, xx AS SINGLE, halfW AS SINGLE
    DIM bend AS SINGLE, rr AS LONG, gg AS LONG, bb AS LONG
    DIM shade AS SINGLE
    rr = _RED32(col): gg = _GREEN32(col): bb = _BLUE32(col)
    bend = 45 + 16.25 * SIN(ang)
    FOR yy = 0 TO INT(h)
        q = yy / h
        xx = x + spread * q + bend * q * q + 8 * SIN(q * 5) * q
        halfW = .4 + w * (1 - q ^ 5) * (.7 + .3 * SIN(q * PI))
        shade = .85 + .15 * q
        LINE (xx - halfW, ROOTY - GRASS_TOP - yy)-(xx + halfW, ROOTY - GRASS_TOP - yy), _RGB32(rr * shade, gg * shade, bb * shade)
        LINE (xx - halfW * .55, ROOTY - GRASS_TOP - yy)-(xx - halfW * .15, ROOTY - GRASS_TOP - yy), _RGB32(rr * shade + 12, gg * shade + 18, bb * shade + 8)
    NEXT
END SUB

SUB Pebble (x AS SINGLE, y AS SINGLE, rx AS SINGLE, ry AS SINGLE, rr AS SINGLE, gg AS SINGLE, bb AS SINGLE)
    DIM yy AS LONG, xx AS LONG, w AS SINGLE, q AS SINGLE, skew AS SINGLE
    DIM p AS SINGLE, f AS SINGLE, leftW AS SINGLE, rightW AS SINGLE
    DIM shade AS SINGLE, nx AS SINGLE, nz AS SINGLE, grain AS SINGLE
    p = RND * 6.28318: skew = RND * .5 - .25
    IF ry < 1 THEN ry = 1
    FOR yy = -INT(ry) TO INT(ry)
        q = yy / ry
        w = rx * SQR(1 - q * q)
        leftW = w * (1 + .19 * SIN(q * 4 + p))
        rightW = w * (1 + .16 * COS(q * 5 + p))
        FOR xx = -INT(leftW) TO INT(rightW)
            nx = xx / (w + .01)
            nz = 1 - nx * nx - q * q
            IF nz < 0 THEN nz = 0
            grain = RND * .10 - .05
            shade = .72 + .26 * SQR(nz) - .22 * q - .12 * nx + grain
            IF shade < .35 THEN shade = .35
            IF shade > 1.25 THEN shade = 1.25
            PSET (x + xx + skew * yy, y + yy), _RGB32(rr * shade, gg * shade, bb * shade)
        NEXT
    NEXT
END SUB

' Curved lanceolate leaf, shaded halves and subtle veins.
SUB BroadLeaf (x AS SINGLE, y AS SINGLE, ln AS SINGLE, wid AS SINGLE, ang AS SINGLE, phase AS SINGLE, col AS LONG)
    DIM j AS LONG, q AS SINGLE, xx AS SINGLE, yy AS SINGLE, ww AS SINGLE
    DIM nx AS SINGLE, ny AS SINGLE, dx AS SINGLE, dy AS SINGLE
    DIM rr AS LONG, gg AS LONG, bb AS LONG, shade AS SINGLE
    DIM px AS SINGLE, py AS SINGLE, pw AS SINGLE, pnx AS SINGLE, pny AS SINGLE
    DIM vx AS SINGLE, vy AS SINGLE, vq AS SINGLE, vw AS SINGLE
    rr = _RED32(col): gg = _GREEN32(col): bb = _BLUE32(col)
    FOR j = 0 TO INT(ln * 2)
        q = j / (ln * 2)
        xx = x + SIN(ang) * ln * q + (8 * SIN(phase) + 10 * SIN(ang)) * q * q
        yy = y - COS(ang) * ln * q + 12 * q * q * ABS(SIN(ang))
        dx = SIN(ang) * ln + 2 * (8 * SIN(phase) + 10 * SIN(ang)) * q
        dy = -COS(ang) * ln + 24 * q * ABS(SIN(ang))
        nx = -dy / SQR(dx * dx + dy * dy): ny = dx / SQR(dx * dx + dy * dy)
        IF q < .22 THEN
            ww = 1.5 + q * 2
        ELSE
            ww = .5 + wid * SIN(3.14159265 * (q - .22) / .78) ^ .85
        END IF
        shade = .85 + .15 * q
        LINE (xx - nx * ww, yy - ny * ww)-(xx, yy), _RGB32(rr * shade, gg * shade, bb * shade)
        LINE (xx, yy)-(xx + nx * ww, yy + ny * ww), _RGB32(rr * shade * .8, gg * shade * .82, bb * shade * .85)
        IF j > 0 THEN LINE (px, py)-(xx, yy), _RGB32(rr + 24, gg + 30, bb + 13)
        px = xx: py = yy
    NEXT
    FOR j = 0 TO INT(ln * 2) STEP 18
        q = j / (ln * 2)
        xx = x + SIN(ang) * ln * q + (8 * SIN(phase) + 10 * SIN(ang)) * q * q
        yy = y - COS(ang) * ln * q + 12 * q * q * ABS(SIN(ang))
        dx = SIN(ang) * ln + 2 * (8 * SIN(phase) + 10 * SIN(ang)) * q
        dy = -COS(ang) * ln + 24 * q * ABS(SIN(ang))
        nx = -dy / SQR(dx * dx + dy * dy): ny = dx / SQR(dx * dx + dy * dy)
        IF q > .28 AND q < .86 THEN
            vq = q + .07
            vx = x + SIN(ang) * ln * vq + (8 * SIN(phase) + 10 * SIN(ang)) * vq * vq
            vy = y - COS(ang) * ln * vq + 12 * vq * vq * ABS(SIN(ang))
            vw = wid * SIN(3.14159265 * (vq - .22) / .78) ^ .85 * .65
            LINE (xx, yy)-(vx - nx * vw, vy - ny * vw), _RGB32(rr + 12, gg + 15, bb + 6)
            LINE (xx, yy)-(vx + nx * vw, vy + ny * vw), _RGB32(rr + 12, gg + 15, bb + 6)
        END IF
    NEXT
END SUB


SUB SchoolAnchors (gx() AS SINGLE, gy() AS SINGLE)
    DIM n AS LONG, j AS LONG, attempt AS LONG, ok AS LONG
    DIM x AS SINGLE, y AS SINGLE, a AS SINGLE, rad AS SINGLE
    gx(1) = 0: gy(1) = 0
    FOR n = 2 TO 10
        FOR attempt = 1 TO 500
            a = RND * 6.2831853: rad = SQR(RND)
            x = SCHOOL_HALF_X + SCHOOL_HALF_X * rad * COS(a): y = 85 * rad * SIN(a)
            ok = -1
            FOR j = 1 TO n - 1
                IF ((x - gx(j)) / SCHOOL_MIN_X) ^ 2 + ((y - gy(j)) / 30) ^ 2 < 1 THEN ok = 0
            NEXT
            IF ok THEN EXIT FOR
        NEXT
        gx(n) = x: gy(n) = y
    NEXT
END SUB

SUB FishDownsample (src AS LONG, dst AS LONG)
    DIM xx AS LONG, yy AS LONG, ix AS LONG, iy AS LONG, cc AS _UNSIGNED LONG
    DIM ar AS LONG, ag AS LONG, ab AS LONG, aa AS LONG, av AS LONG
    DIM oldSrc AS LONG, oldDst AS LONG
    oldSrc = _SOURCE: oldDst = _DEST
    _SOURCE src: _DEST dst
    _DONTBLEND
    FOR yy = 0 TO _HEIGHT(dst) - 1
        FOR xx = 0 TO _WIDTH(dst) - 1
            ar = 0: ag = 0: ab = 0: aa = 0
            FOR iy = 0 TO 3
                FOR ix = 0 TO 3
                    cc = POINT(xx * 4 + ix, yy * 4 + iy)
                    av = _ALPHA32(cc)
                    aa = aa + av
                    ar = ar + _RED32(cc) * av: ag = ag + _GREEN32(cc) * av: ab = ab + _BLUE32(cc) * av
                NEXT
            NEXT
            IF aa > 0 THEN PSET (xx, yy), _RGBA32(ar / aa, ag / aa, ab / aa, aa / 16)
        NEXT
    NEXT
    _SOURCE oldSrc: _DEST oldDst
END SUB

SUB DrawNeon (sx AS SINGLE, phase AS SINGLE)
    DIM xx AS LONG, yy AS LONG, ww AS LONG, hh AS LONG
    DIM px AS SINGLE, py AS SINGLE, q AS SINGLE, topY AS SINGLE, botY AS SINGLE
    DIM z AS SINGLE, midY AS SINGLE, shade AS SINGLE, tex AS SINGLE, tail AS SINGLE
    DIM fin AS SINGLE, ey AS SINGLE, ex AS SINGLE, rr AS SINGLE, stripe AS SINGLE
    DIM redEdge AS SINGLE, redMix AS SINGLE
    DIM cc AS _UNSIGNED LONG
    ww = _WIDTH(_DEST): hh = _HEIGHT(_DEST)
    tail = 3.5 * SIN(phase)
    FOR yy = 0 TO hh - 1
        py = yy * 40! / hh - 20
        FOR xx = 0 TO ww - 1
            px = (xx * 80! / ww - 40) / (sx * 1.2)
            cc = 0
            ' Forked translucent tail, with curved lobes and fin rays.
            IF px >= 12 AND px <= 25 THEN
                q = (px - 12) / 13: z = py - tail * q
                fin = 1.6 + 7.5 * SIN(q * 1.7)
                IF ABS(z) <= fin AND ABS(z) >= 5.5 * q ^ 2 THEN cc = _RGBA32(110, 154, 168, 105 + 45 * COS(z * 2.4 / (q + .3)) ^ 2)
            END IF
            IF px >= -6 AND px <= 9 THEN
                q = (px + 6) / 15
                fin = SIN(q * 3.14159265)
                IF py < -3 AND py > -3 - 10 * fin THEN cc = _RGBA32(125, 163, 177, 115 + 30 * COS(px * 2) ^ 2)
                IF py > 3 AND py < 3 + 7 * fin THEN cc = _RGBA32(125, 163, 177, 100 + 25 * COS(px * 2) ^ 2)
            END IF
            IF px >= -19 AND px <= 16 THEN
                q = (px + 19) / 35
                z = ABS(SIN(q * 3.14159265)) ^ .65
                topY = -7.2 * z * (1.2 - .65 * q)
                botY = 7.4 * z * (1.2 - .7 * q)
                IF py >= topY AND py <= botY THEN
                    midY = (py - topY) / (botY - topY + .001)
                    tex = 3 * SIN(px * 3 + py * 2) * COS(py * 3)
                    shade = .58 + .42 * SIN(midY * 2.1)
                    cc = _RGB32(145 * shade + tex, 164 * shade + tex, 170 * shade + tex)
                    stripe = -1.6 - .8 * SIN(q * 3.14159265)
                    IF px > -15 AND ABS(py - stripe) < 1.15 * z + .35 THEN
                        shade = 1 - .45 * ABS(py - stripe) / (1.15 * z + .35)
                        cc = _RGB32(15 + 35 * shade, 115 + 135 * shade, 220 + 35 * shade)
                    END IF
                    IF py > .1 AND py < botY - .5 * z THEN
                        ' Full V-shaped anterior edge, feathered into the silver belly.
                        redEdge = -8 + 14 * ABS(2 * (py - .1) / (botY - .5 * z - .1 + .001) - 1)
                        redMix = (px - redEdge) / 2.5
                        IF redMix > 1 THEN redMix = 1
                        IF redMix > 0 THEN
                            redMix = redMix * redMix * (3 - 2 * redMix)
                            cc = _RGB32(_RED32(cc) * (1 - redMix) + (210 + 35 * SIN(midY * 3)) * redMix, _GREEN32(cc) * (1 - redMix) + (27 + 22 * midY) * redMix, _BLUE32(cc) * (1 - redMix) + (42 + 15 * midY) * redMix)
                        END IF
                    END IF
                END IF
            END IF
            ex = px + 14: ey = py + 1.4: rr = ex * ex + ey * ey
            IF rr < 5.3 THEN cc = _RGB32(172, 190, 188)
            IF rr < 3.1 THEN cc = _RGB32(13, 24, 31)
            IF (ex + .55) ^ 2 + (ey + .65) ^ 2 < .42 THEN cc = _RGB32(238, 250, 250)
            IF cc <> 0 THEN PSET (xx, yy), cc
        NEXT
    NEXT
END SUB

SUB DrawCory (sx AS SINGLE, phase AS SINGLE, mode AS LONG)
    DIM xx AS LONG, yy AS LONG, ww AS LONG, hh AS LONG
    DIM px AS SINGLE, py AS SINGLE, q AS SINGLE, z AS SINGLE, topY AS SINGLE, botY AS SINGLE
    DIM shade AS SINGLE, tail AS SINGLE, nose AS SINGLE, fin AS SINGLE, rr AS SINGLE, ex AS SINGLE, ey AS SINGLE
    DIM mott AS SINGLE, cc AS _UNSIGNED LONG
    ww = _WIDTH(_DEST): hh = _HEIGHT(_DEST)
    tail = 3 * SIN(phase)
    IF mode = 2 THEN tail = 9 * SIN(phase)
    IF mode = 1 THEN nose = 2 + SIN(phase)
    FOR yy = 0 TO hh - 1
        FOR xx = 0 TO ww - 1
            px = (xx * 96! / ww - 48) / sx
            py = yy * 48! / hh - 24
            cc = 0
            IF px >= 22 AND px <= 40 THEN
                q = (px - 22) / 18: z = py - tail * q
                fin = 2 + 9 * SIN(q * 1.65)
                IF ABS(z) <= fin AND ABS(z) >= 5 * q ^ 2 THEN cc = _RGBA32(100, 107, 89, 125 + 50 * COS(z * 1.5 / (q + .3)) ^ 2)
            END IF
            IF px >= -15 AND px <= 10 THEN
                q = (px + 15) / 25
                fin = ABS(SIN(q * 3.14159265)) ^ .8 * (1.3 - q * .6)
                IF py < -7 AND py > -7 - 14 * fin THEN cc = _RGBA32(91, 101, 83, 150 + 35 * COS(px * 1.8) ^ 2)
            END IF
            IF px >= -34 AND px <= 28 THEN
                q = (px + 34) / 62: z = ABS(SIN(q * 3.14159265)) ^ .55
                topY = -15 * z * (1.35 - .85 * q) + nose * (1 - q)
                botY = 8.5 * z * (1.25 - .55 * q) + nose * (1 - q)
                IF py >= topY AND py <= botY THEN
                    shade = .65 + .35 * SIN((py - topY) / (botY - topY + .001) * 2.2)
                    mott = SIN(px * .71 + SIN(py * .73)) + COS(py * .82 + px * .23) + .4 * SIN(px * 1.3 - py * 1.7)
                    IF mott > .55 THEN shade = shade * .56
                    IF py > botY - 2 THEN shade = shade * 1.15
                    IF ABS(SIN(px * .65 + py * .16)) < .12 THEN shade = shade * .88
                    cc = _RGB32(116 * shade * .8, 120 * shade * .8, 98 * shade * .8)
                END IF
            END IF
            IF px >= -16 AND px <= 6 THEN
                q = (px + 16) / 22
                IF ABS(py - (5 + 7 * q + SIN(phase) * q)) < 2.5 * SIN(q * 3.14159265) THEN cc = _RGBA32(119, 127, 105, 205)
            END IF
            ex = px + 23: ey = py + 4 - nose: rr = ex * ex + ey * ey
            IF rr < 12 THEN cc = _RGB32(175, 171, 130)
            IF rr < 7 THEN cc = _RGB32(18, 26, 25)
            IF (ex + .8) ^ 2 + (ey + .9) ^ 2 < 1 THEN cc = _RGB32(232, 235, 213)
            IF px >= -43 AND px <= -30 THEN
                q = (-30 - px) / 13
                IF ABS(py - (4 + nose + q * (7 + SIN(phase)))) < .45 OR ABS(py - (5 + nose + q * (10 - SIN(phase)))) < .4 THEN cc = _RGBA32(154, 151, 123, 220)
            END IF
            IF cc <> 0 THEN PSET (xx, yy), cc
        NEXT
    NEXT
END SUB

SUB DrawSnail (kind AS LONG, frameNo AS LONG)
    DIM xx AS LONG, yy AS LONG, rr AS SINGLE, aa AS SINGLE, shade AS SINGLE
    DIM shellX AS SINGLE, shellY AS SINGLE, footScale AS SINGLE, mouthR AS SINGLE
    DIM rot AS SINGLE, px AS SINGLE, py AS SINGLE, col AS LONG
    DIM spiral AS SINGLE, ridge AS SINGLE, dome AS SINGLE, growth AS SINGLE, hue AS SINGLE
    shellX = 32: shellY = 44
    footScale = 1
    IF frameNo >= 8 THEN footScale = 1 - (frameNo - 7) / 8
    IF footScale < 0 THEN footScale = 0
    IF frameNo >= 16 THEN rot = (frameNo - 16) * 2 * 3.14159265 / 8
    FOR yy = -21 TO 21
        FOR xx = -21 TO 21
            rr = SQR(xx * xx + yy * yy)
            IF rr <= 21 THEN
                aa = _ATAN2(yy, xx) - rot
                dome = SQR(1 - (rr / 21) ^ 2)
                spiral = COS(aa - 5.2 * LOG(1 + rr / 4))
                ridge = ((1 + spiral) / 2) ^ 12
                growth = COS(aa * 18 + rr * .65 + SIN(aa * 3))
                shade = .47 + .48 * dome - .16 * (xx + yy) / 30 - .27 * ridge + .045 * growth
                IF shade < .18 THEN shade = .18
                IF shade > 1.15 THEN shade = 1.15
                hue = kind * 7
                col = _RGB32((166 + hue) * shade, (122 + kind * 3) * shade, (78 - kind * 5) * shade)
                PSET (shellX + xx, shellY + yy), col
            END IF
        NEXT
    NEXT
    IF footScale > 0 THEN
        FOR yy = -INT(27 * footScale) TO INT(25 * footScale)
            FOR xx = -12 TO 12
                rr = (xx / 12) ^ 2 + (yy / (28 * footScale)) ^ 2
                IF rr <= 1 THEN
                    shade = .7 + .3 * (1 - rr)
                    PSET (32 + xx, 38 + yy), _RGB32(195 * shade, 183 * shade, 143 * shade)
                END IF
            NEXT
        NEXT
        IF frameNo < 8 THEN
            mouthR = 2 + 3 * (1 + SIN(frameNo * 3.14159265 / 4)) / 2
            Oval 32!, 15!, mouthR + 1, mouthR * .7 + 1, _RGB32(214, 188, 155)
            Oval 32!, 15!, mouthR, mouthR * .7, _RGB32(100, 72, 62)
            LINE (25, 16)-(17, 5), _RGB32(182, 170, 130)
            LINE (39, 16)-(47, 5), _RGB32(182, 170, 130)
        END IF
    END IF
END SUB

' Shrimp art uses a 4x transparent horizontal master.
' Local origin = the contact point of the feet, x forward, y down.
SUB ShrimpStroke (ax AS SINGLE, ay AS SINGLE, ex AS SINGLE, ey AS SINGLE, ink AS LONG)
    DIM len0 AS SINGLE, nx AS SINGLE, ny AS SINGLE, st AS LONG
    len0 = SQR((ex - ax) ^ 2 + (ey - ay) ^ 2)
    IF len0 < .01 THEN EXIT SUB
    nx = -(ey - ay) / len0: ny = (ex - ax) / len0
    ' Dark edge plus a near-opaque colored core, about 2 px / 1.25 px at
    ' display resolution. The normal offsets work on every rotating segment.
    FOR st = -4 TO 4
        LINE ((SHR_ANCHOR_X + ax) * 4 + nx * st, (SHR_ANCHOR_Y + ay) * 4 + ny * st)-((SHR_ANCHOR_X + ex) * 4 + nx * st, (SHR_ANCHOR_Y + ey) * 4 + ny * st), _RGBA32(69, 13, 19, _ALPHA32(ink))
    NEXT
    FOR st = -2 TO 2
        LINE ((SHR_ANCHOR_X + ax) * 4 + nx * st, (SHR_ANCHOR_Y + ay) * 4 + ny * st)-((SHR_ANCHOR_X + ex) * 4 + nx * st, (SHR_ANCHOR_Y + ey) * 4 + ny * st), ink
    NEXT
END SUB

SUB DrawShrimpArt (poseNo AS LONG)
    DIM phase AS SINGLE, stride AS SINGLE, tuck AS SINGLE, feel AS SINGLE
    DIM leg AS LONG, ax AS SINGLE, kneeX AS SINGLE, kneeY AS SINGLE, toeX AS SINGLE, toeY AS SINGLE
    DIM xx AS LONG, yy AS LONG, px AS SINGLE, py AS SINGLE
    DIM q AS SINGLE, bcy AS SINGLE, rad AS SINGLE, shade AS SINGLE, ridge AS SINGLE
    DIM ex AS SINGLE, ey AS SINGLE, shellQ AS SINGLE, redVal AS SINGLE, greenVal AS SINGLE, blueVal AS SINGLE
    DIM cc AS _UNSIGNED LONG, ink AS LONG
    phase = 2 * PI * (poseNo MOD 8) / 8
    IF poseNo = 8 THEN tuck = 1
    feel = SIN(phase)
    ' Five rear walking legs, independently flexed behind the near pair.
    ' The shell is raised 4 px so the articulated limbs are clearly visible.
    FOR leg = 0 TO 4
        ax = -5 + 4.1 * leg
        stride = SIN(phase + leg * PI * .8 + PI)
        kneeX = ax + 2.4 + 3.1 * stride
        kneeY = -7 - 2 * tuck
        toeX = ax - 2 + 5.2 * stride
        toeY = -1.5 - 2.1 * ABS(stride) - 2.9 * tuck
        ink = _RGBA32(184, 57, 48, 240)
        ShrimpStroke ax, -13!, kneeX, kneeY, ink
        ShrimpStroke kneeX, kneeY, toeX, toeY, ink
    NEXT
    ' Five smaller abdominal swimmerets.
    FOR leg = 0 TO 4
        ax = -16 + leg * 3.4
        ShrimpStroke ax, -14!, ax - 2.6, -8.5 - tuck * 1.6 + 1.1 * SIN(phase + leg), _RGBA32(231, 100, 75, 240)
    NEXT
    ' Longer, high-contrast mobile antennae; two distinct curved silhouettes.
    ink = _RGBA32(255, 181, 154, 255)
    ShrimpStroke 17!, -19!, 26!, -27! - feel * 1.5, ink
    ShrimpStroke 26!, -27! - feel * 1.5, 37!, -33! - feel * 2, ink
    ShrimpStroke 37!, -33! - feel * 2, 46!, -35! - feel * 2, ink
    ink = _RGBA32(255, 156, 123, 250)
    ShrimpStroke 17!, -19!, 28!, -17! + feel * 1.4, ink
    ShrimpStroke 28!, -17! + feel * 1.4, 38!, -11! + feel * 2, ink
    ShrimpStroke 38!, -11! + feel * 2, 46!, -3! + feel * 2, ink
    ShrimpStroke 16!, -17!, 28!, -13!, _RGBA32(255, 167, 130, 255)
    ShrimpStroke 16!, -18!, 25!, -22!, _RGBA32(255, 167, 130, 255)
    ' Sculpted body with curved abdomen, six articulated segments and carapace.
    FOR yy = 0 TO _HEIGHT(_DEST) - 1
        py = (yy + .5) / 4 - SHR_ANCHOR_Y + 4
        IF py >= -22 AND py <= -2 THEN
            FOR xx = 0 TO _WIDTH(_DEST) - 1
                px = (xx + .5) / 4 - SHR_ANCHOR_X
                cc = 0
                ' Translucent pointed, divided tail fan.
                IF px >= -24 AND px <= -15 THEN
                    q = (px + 24) / 9
                    bcy = -11 + 2.2 * q
                    IF ABS(py - bcy) <= 1.3 + 3.4 * SIN(q * 2.4) AND ABS(py - bcy) >= .9 * (1 - q) THEN
                        shade = .72 + .28 * q
                        cc = _RGBA32(231 * shade, 57 * shade, 39 * shade, 195 + 55 * q)
                    END IF
                END IF
                IF px >= -19 AND px <= 6 THEN
                    q = (px + 19) / 25
                    bcy = -10.2 - 2.4 * q + tuck * 1.6 * (1 - q)
                    rad = 2.2 + 3.8 * SIN(q * 1.85)
                    shellQ = (py - bcy) / rad
                    IF ABS(shellQ) <= 1 THEN
                        shade = .58 + .42 * SQR(1 - shellQ * shellQ) - .18 * shellQ
                        ridge = ABS(SIN((px + .14 * (py - bcy) ^ 2) * PI / 4.25))
                        IF ridge < .17 THEN shade = shade * (.72 + 1.2 * ridge)
                        redVal = 255 * shade: greenVal = 49 * shade: blueVal = 35 * shade
                        IF shellQ < -.36 THEN
                            greenVal = greenVal + 110 * (-shellQ - .36)
                            blueVal = blueVal + 78 * (-shellQ - .36)
                        END IF
                        IF ABS(shellQ + .56) < .11 AND ridge > .45 THEN
                            redVal = 255
                            greenVal = greenVal + 32: blueVal = blueVal + 26
                        END IF
                        IF redVal > 255 THEN redVal = 255
                        cc = _RGB32(redVal, greenVal, blueVal)
                    END IF
                END IF
                ' Smooth large cephalothorax. Red-orange rim, darker ventral shell.
                ex = (px - 8.3) / 10.1: ey = (py + 13.1) / 6.35
                shellQ = ex * ex + ey * ey
                IF shellQ <= 1 THEN
                    shade = .68 + .32 * SQR(1 - shellQ) - ey * .17
                    redVal = 251 * shade
                    IF redVal > 255 THEN redVal = 255
                    greenVal = 37 * shade + 40 * (1 - shellQ) - ey * 17
                    blueVal = 25 * shade + 14 * (1 - shellQ)
                    cc = _RGB32(redVal, greenVal, blueVal)
                    IF (px - 5) ^ 2 / 32 + (py + 16.8) ^ 2 / 1.4 <= 1 THEN cc = _RGB32(255, 120, 94)
                END IF
                ' Narrow serrated rostrum projecting beyond the head.
                IF px >= 14 AND px <= 21 THEN
                    q = (px - 14) / 7
                    IF ABS(py - (-14.4 - 2.1 * q)) <= 2.1 * (1 - q) + .18 THEN cc = _RGB32(241, 65, 42)
                END IF
                ' Glossy dark eye, highlight, and a subtle red orbital rim.
                ex = px - 14.3: ey = py + 16.1
                shellQ = ex * ex + ey * ey
                IF shellQ < 5.3 THEN cc = _RGB32(129, 35, 29)
                IF shellQ < 3.4 THEN cc = _RGB32(22, 14, 17)
                IF (ex + .48) ^ 2 + (ey + .65) ^ 2 < .42 THEN cc = _RGB32(255, 222, 201)
                IF cc <> 0 THEN PSET (xx, yy), cc
            NEXT
        END IF
    NEXT
    ' Near walking legs on top of the ventral shell, with visible joints.
    FOR leg = 0 TO 4
        ax = -5 + 4.1 * leg
        stride = SIN(phase + leg * PI * .8)
        kneeX = ax + 1.6 + 3.4 * stride
        kneeY = -6.5 - 2.2 * tuck
        toeX = ax - 3.6 + 5.5 * stride
        toeY = -2.2 * ABS(stride) - 3.2 * tuck
        ShrimpStroke ax, -12.5!, kneeX, kneeY, _RGBA32(255, 106, 76, 255)
        ShrimpStroke kneeX, kneeY, toeX, toeY, _RGBA32(255, 151, 110, 255)
    NEXT
    ' Fine foreground feeding appendage near the mouth.
    ShrimpStroke 13!, -13!, 18!, -8! - tuck * 1.8, _RGBA32(255, 132, 91, 255)
    ShrimpStroke 18!, -8! - tuck * 1.8, 22!, -10! - tuck * 1.8 + feel, _RGBA32(255, 172, 124, 255)
END SUB

' Rotate/mirror into a small cached pose with alpha-weighted supersampling.
' The normal stays above the deck regardless of which way the shrimp faces.
SUB ShrimpRotate (srcImg AS LONG, dstImg AS LONG, tilt AS SINGLE, facing AS LONG)
    DIM oldSrc AS LONG, oldDst AS LONG, xx AS LONG, yy AS LONG, ix AS LONG, iy AS LONG
    DIM ww AS LONG, hh AS LONG, sx0 AS SINGLE, sy0 AS SINGLE, ca AS SINGLE, sa AS SINGLE
    DIM localX AS SINGLE, localY AS SINGLE, srcX AS LONG, srcY AS LONG
    DIM cc AS _UNSIGNED LONG, av AS LONG, ar AS LONG, ag AS LONG, ab AS LONG, aa AS LONG
    oldSrc = _SOURCE: oldDst = _DEST
    _SOURCE srcImg: _DEST dstImg
    _DONTBLEND
    CLS , _RGBA32(0, 0, 0, 0)
    ww = _WIDTH(srcImg): hh = _HEIGHT(srcImg)
    ca = COS(tilt): sa = SIN(tilt)
    FOR yy = 0 TO _HEIGHT(dstImg) - 1
        FOR xx = 0 TO _WIDTH(dstImg) - 1
            ar = 0: ag = 0: ab = 0: aa = 0
            FOR iy = 0 TO 3
                sy0 = yy - SHR_H / 2 + (iy + .5) / 4
                FOR ix = 0 TO 3
                    sx0 = xx - SHR_W / 2 + (ix + .5) / 4
                    localX = (sx0 * ca + sy0 * sa) * facing
                    localY = -sx0 * sa + sy0 * ca
                    srcX = INT((SHR_ANCHOR_X + localX) * 4): srcY = INT((SHR_ANCHOR_Y + localY) * 4)
                    IF srcX >= 0 AND srcX < ww AND srcY >= 0 AND srcY < hh THEN
                        cc = POINT(srcX, srcY)
                        av = _ALPHA32(cc)
                        aa = aa + av
                        ar = ar + _RED32(cc) * av
                        ag = ag + _GREEN32(cc) * av
                        ab = ab + _BLUE32(cc) * av
                    END IF
                NEXT
            NEXT
            IF aa > 0 THEN PSET (xx, yy), _RGBA32(ar / aa, ag / aa, ab / aa, aa / 16)
        NEXT
    NEXT
    _BLEND
    _SOURCE oldSrc: _DEST oldDst
END SUB

' $INCLUDE: 'wallpaper.bi'
' $INCLUDE: 'wallpaper2.bi'
' $INCLUDE: 'wallpaper3.bi'
' $INCLUDE: 'uboot.bi'
