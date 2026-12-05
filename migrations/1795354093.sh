echo "Let Intel GPUs map all of RAM but 8 GiB, not half"

# Omarchy raised the cap for Intel graphics on xe in this migration, after
# 1794855305 had done it for AMD. Here omarchy-apply-gpu-memory covered both
# from the start, and 1794855305 ran it, so there is nothing left to do.
exit 0
