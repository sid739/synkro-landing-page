# The colour grades shared by the intro film (prepare-footage.sh) and the homepage reel (make-reel.sh).
# The film stays bright and clear: mid-tones lifted while blacks stay black (lifting everything reads
# as faded), then contrast, colour and a little sharpening.
CLEAR="eq=contrast=1.12:saturation=1.22,unsharp=5:5:0.45,"
# Daylight and studio shots.
LIGHT="curves=all='0/0 0.5/0.54 1/1',$CLEAR"
# Dim interiors and night shots: a stronger mid-tone lift.
BRIGHT="curves=all='0/0 0.1/0.17 0.3/0.48 0.6/0.79 1/1',$CLEAR"
