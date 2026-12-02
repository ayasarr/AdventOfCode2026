from pynq import Overlay, allocate
from time import sleep
import numpy as np

ol = Overlay("aoc2.bit")                          # needs aoc2.hwh next to it
code = {"r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5}
steps = [code[c] for c in open("input.txt").read() if c in code]   # one number per letter
buf = allocate(shape=(len(steps),), dtype=np.uint32)
buf[:] = steps

for part in (1, 2):
    ol.GPIO_PARTSW.write(0, part - 1)             # 0: part 1, 1: part 2
    ol.GPIO_RST.write(0, 1)                       # reset pulse
    ol.GPIO_RST.write(0, 0)
    ol.axi_dma_0.sendchannel.transfer(buf)        # DMA sends the program, tLast on the final step
    ol.axi_dma_0.sendchannel.wait()
    sleep(0.01)                                   # part 2 still walks for len(steps) clocks after the stream

    total = ol.GPIO_TOTAL.read(0)
    print(f"part {part}: total distance = {total}")
