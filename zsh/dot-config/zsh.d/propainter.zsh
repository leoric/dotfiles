# Setup (macOS Apple Silicon, Python 3.13):
#   brew install ffmpeg
#   git clone https://github.com/sczhou/ProPainter.git ~/Applications/ProPainter && cd ~/Applications/ProPainter
#   python3.13 -m venv .venv && .venv/bin/pip install -U pip torch torchvision torchaudio -r requirements.txt git+https://github.com/QuantumWars/propainter-delogo.git
#   .venv/bin/python -c "p='model/misc.py'; open(p,'w').write(open(p).read().replace('if torch.cuda.is_available():','if torch.backends.mps.is_available(): return torch.device(\"mps\")\n    if torch.cuda.is_available():',1))"

# Usage
#   Scrub with the top slider (or , / . keys for single-frame stepping).
#   Press I to mark In (start) where the watermark appears.
#   Press O to mark Out (end) where it disappears (skip I/O to process the full video, or press R to reset).
#   On any frame where the watermark is visible, press Enter or Space to drag the bounding box, then Enter/Space again to confirm.


delogo() {
  local PROPAINTER_DIR="$HOME/Applications/ProPainter"
  local PY_BIN="$PROPAINTER_DIR/.venv/bin/python"
  local DELOGO_BIN="$PROPAINTER_DIR/.venv/bin/propainter-delogo"

  if [[ -z "$1" || ! -f "$1" ]]; then
    echo "Usage: delogo <video_file> [high|med|fast] [extra_propainter_flags...]"
    return 1
  fi

  local input_file="${1:A}"
  local quality="${2:-high}"
  local output_file="${input_file:r}_clean.mp4"
  shift $(( $# >= 2 ? 2 : 1 ))

  local proc_scale="1.0"
  case "$quality" in
    fast) proc_scale="0.5" ;;
    med)  proc_scale="0.75" ;;
    high) proc_scale="1.0" ;;
    *)
      # If 2nd arg wasn't a preset name, treat it as an extra CLI flag
      set -- "$quality" "$@"
      proc_scale="1.0"
      ;;
  esac

  # 1. Interactive scrubber + exact frame In/Out markers + tight ROI box selector
  local result
  result=$("$PY_BIN" -c '
import cv2, os, sys

out_fd = os.dup(1)
os.dup2(2, 1)

cap = cv2.VideoCapture(sys.argv[1])
if not cap.isOpened():
    sys.exit(1)

total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
fps = cap.get(cv2.CAP_PROP_FPS) or 30.0
orig_w = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
orig_h = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
scale = min(1.0, 1280.0 / max(orig_w, 1))

win = "Scrub: [Arrows] Step  [I] In  [O] Out  [R] Full  [SPACE/ENTER] Tight Box  [Q] Cancel"
cv2.namedWindow(win, cv2.WINDOW_AUTOSIZE)

state = {"idx": 0, "in_f": None, "out_f": None, "dirty": True, "frame": None}

def on_trackbar(val):
    state["idx"] = val
    state["dirty"] = True

cv2.createTrackbar("Frame", win, 0, max(total_frames - 1, 1), on_trackbar)

while True:
    if state["dirty"]:
        cap.set(cv2.CAP_PROP_POS_FRAMES, state["idx"])
        ok, frame = cap.read()
        if ok and frame is not None:
            state["frame"] = frame
        state["dirty"] = False

    if state["frame"] is None:
        break

    disp = cv2.resize(state["frame"], (int(orig_w * scale), int(orig_h * scale))) if scale < 1.0 else state["frame"].copy()
    cur_f = state["idx"]
    in_f = state["in_f"]
    out_f = state["out_f"]
    in_txt = f"f{in_f} ({in_f/fps:.2f}s)" if in_f is not None else "START"
    out_txt = f"f{out_f} ({out_f/fps:.2f}s)" if out_f is not None else "END"
    hud = f"Frame: {cur_f} ({cur_f/fps:.2f}s) | IN [I]: {in_txt} | OUT [O]: {out_txt}"

    cv2.rectangle(disp, (0, 0), (disp.shape[1], 34), (0, 0, 0), -1)
    cv2.putText(disp, hud, (10, 23), cv2.FONT_HERSHEY_SIMPLEX, 0.58, (0, 255, 255), 2, cv2.LINE_AA)
    cv2.imshow(win, disp)

    key = cv2.waitKeyEx(20)
    if key in (27, ord("q"), ord("Q")):
        cap.release()
        cv2.destroyAllWindows()
        cv2.waitKey(1)
        sys.exit(1)
    elif key in (ord("i"), ord("I"), ord("[")):
        state["in_f"] = state["idx"]
    elif key in (ord("o"), ord("O"), ord("]")):
        state["out_f"] = state["idx"]
    elif key in (ord("r"), ord("R")):
        state["in_f"] = None
        state["out_f"] = None
    elif key in (63234, 2, 81, ord(",")):
        state["idx"] = max(0, state["idx"] - 1)
        cv2.setTrackbarPos("Frame", win, state["idx"])
        state["dirty"] = True
    elif key in (63235, 3, 83, ord(".")):
        state["idx"] = min(total_frames - 1, state["idx"] + 1)
        cv2.setTrackbarPos("Frame", win, state["idx"])
        state["dirty"] = True
    elif key in (13, 32):
        roi_disp = cv2.resize(state["frame"], (int(orig_w * scale), int(orig_h * scale))) if scale < 1.0 else state["frame"]
        rx, ry, rw, rh = cv2.selectROI(win, roi_disp, fromCenter=False)
        cap.release()
        cv2.destroyAllWindows()
        cv2.waitKey(1)
        if rw == 0 or rh == 0:
            sys.exit(1)
        # Keep box tight to watermark; snap to even pixels for 4:2:0 alignment
        x = (int(round(rx / scale)) // 2) * 2
        y = (int(round(ry / scale)) // 2) * 2
        w = min(orig_w - x, ((int(round(rw / scale)) + 1) // 2) * 2)
        h = min(orig_h - y, ((int(round(rh / scale)) + 1) // 2) * 2)
        start_f = state["in_f"] if state["in_f"] is not None else 0
        end_f = state["out_f"] if state["out_f"] is not None else (total_frames - 1)
        os.write(out_fd, f"{x} {y} {w} {h} {start_f} {end_f}\n".encode())
        sys.exit(0)
' "$input_file") || {
    echo "Selection canceled."
    return 1
  }

  local parts=(${=result})
  local x="${parts[1]}" y="${parts[2]}" w="${parts[3]}" h="${parts[4]}"
  local start_f="${parts[5]}"
  local end_f="${parts[6]}"
  local end_excl=$((end_f + 1))
  local box="$x $y $w $h"

  echo "Box: $box | Frames: $start_f -> $end_f | Scale: $proc_scale"

  local tmp_dir
  tmp_dir=$(mktemp -d)

  # 2. Extract exact frame range [start_f, end_f] losslessly
  ffmpeg -y -v error -i "$input_file" \
    -vf "trim=start_frame=${start_f}:end_frame=${end_excl},setpts=PTS-STARTPTS" \
    -c:v libx264 -crf 0 -preset ultrafast -an "$tmp_dir/target_raw.mp4"

  # 3. Run ProPainter at chosen resolution scale + any extra CLI flags
  PYTORCH_ENABLE_MPS_FALLBACK=1 "$DELOGO_BIN" run \
    --input "$tmp_dir/target_raw.mp4" \
    --output "$tmp_dir/target_clean.mp4" \
    --box ${=box} \
    --proc-scale "$proc_scale" \
    --crf 10 \
    --preset fast \
    --propainter "$PROPAINTER_DIR" \
    "$@"

  # 4. Feather patch border (6px) + frame-lock overlay onto original video
  local src_cs
  src_cs=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_space -of default=nw=1:nk=1 "$input_file")
  local target_matrix="bt709"
  [[ "$src_cs" == "smpte170m" || "$src_cs" == "bt470bg" ]] && target_matrix="bt601"

  local f_pad=6
  local fx=$(( x > f_pad ? x - f_pad : 0 ))
  local fy=$(( y > f_pad ? y - f_pad : 0 ))
  local fw=$(( w + (x - fx) + f_pad ))
  local fh=$(( h + (y - fy) + f_pad ))

  ffmpeg -y -v error \
    -i "$input_file" \
    -i "$tmp_dir/target_clean.mp4" \
    -filter_complex "[0:v]settb=1/1000,setpts=N/1000[base];[1:v]scale=in_color_matrix=bt601:out_color_matrix=${target_matrix},crop=${fw}:${fh}:${fx}:${fy},format=yuva420p,geq=lum='p(X,Y)':cb='p(X,Y)':cr='p(X,Y)':a='255*min(1,min(min(X,W-1-X),min(Y,H-1-Y))/${f_pad})',settb=1/1000,setpts=(N+${start_f})/1000[patch];[base][patch]overlay=${fx}:${fy}:eof_action=pass:enable='between(n,${start_f},${end_f})',setpts=N/(FRAME_RATE*TB)[out]" \
    -map "[out]" -map "0:a?" \
    -c:v libx264 -crf 15 -preset slow -pix_fmt yuv420p \
    -c:a copy "$output_file"

  rm -rf "$tmp_dir"
  echo "Saved clean output to: $output_file"
}
