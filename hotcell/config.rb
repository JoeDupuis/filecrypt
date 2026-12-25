# Thumbnails are made while the browser waits, so the deadline is shorter than the
# 120 seconds the video previewer asks for. file_size and memory match its limits.
HotCell.limits concurrency: 2, queue_size: 16, queue_wait: 10, deadline: 60,
               memory: 1536 * 1024**2, file_size: 128 * 1024**2
