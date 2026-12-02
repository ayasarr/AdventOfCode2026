from pynq import Overlay, allocate, Clocks
import numpy as np

ol = Overlay("aoc1.bit")                          # needs aoc1.hwh next to it
nums = np.loadtxt("input.txt", dtype=np.uint32)   # one number per line
buf = allocate(shape=(len(nums),), dtype=np.uint32)
buf[:] = nums

for part in (1, 2):
    ol.GPIO_PARTSW.write(0, part - 1)             # 0: part 1, 1: part 2
    ol.GPIO_RST.write(0, 1)                       # reset pulse
    ol.GPIO_RST.write(0, 0)
    ol.axi_dma_0.sendchannel.transfer(buf)        # DMA sends the list, tLast on the final number
    ol.axi_dma_0.sendchannel.wait()

    result = ol.GPIO_RESULT.read(0)
    clocks = ol.GPIO_RUNTIME.read(0)
    time_us = clocks / Clocks.fclk0_mhz           # clocks / frequency
    print(f"part {part}: result = {result}, clocks = {clocks}, time = {time_us:.2f} us")
