"""trailers/_work/cut_<k>/*.jpg + sound_<k>.wav -> an MP4 (H.264 + AAC).
blender -b --factory-startup --python tools/trailer/encode.py -- a|b <out.mp4>"""
import glob, os, sys
import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
WORK = os.path.join(ROOT, "trailers", "_work")
k, out = sys.argv[-2], os.path.abspath(sys.argv[-1])
pics = sorted(glob.glob(os.path.join(WORK, "cut_" + k, "*.jpg")))
sc = bpy.context.scene
se = sc.sequence_editor_create()
strips = se.strips if hasattr(se, "strips") else se.sequences
im = strips.new_image("cut", pics[0], 1, 1)
for p in pics[1:]:
    im.elements.append(os.path.basename(p))
im.frame_final_duration = len(pics)
strips.new_sound("sound", os.path.join(WORK, "sound_%s.wav" % k), 2, 1)
r = sc.render
r.fps, r.fps_base = 30, 1.0
sc.frame_start, sc.frame_end = 1, len(pics)
r.resolution_x, r.resolution_y, r.resolution_percentage = 1920, 1080, 100
r.use_sequencer = True
sc.view_settings.view_transform = "Standard"
sc.view_settings.look = "None"
if hasattr(sc, "sequencer_colorspace_settings"):
    sc.sequencer_colorspace_settings.name = "sRGB"
if hasattr(r.image_settings, "media_type"):
    r.image_settings.media_type = "VIDEO"
r.image_settings.file_format = "FFMPEG"
f = r.ffmpeg
f.format, f.codec = "MPEG4", "H264"
f.constant_rate_factor = "MEDIUM"
f.ffmpeg_preset = "GOOD"
f.gopsize = 15
f.audio_codec, f.audio_bitrate = "AAC", 256
r.ffmpeg.audio_mixrate = 48000
r.filepath = out
r.use_file_extension = False
bpy.ops.render.render(animation=True)
print("[encode] %s %d frames %.2f s %.1f MB" % (out, len(pics), len(pics) / 30.0, os.path.getsize(out) / 1e6))
