// SparseResultsKO.asm
// Final BR Results repair for sparse native P3/P4 layouts.
//
// The inherited P5/P6 KO append hook is at ROM 0x00154A50. When the final
// native Results slot is absent, the original branch skipped directly to the
// epilogue. Retarget it by one instruction so sparse layouts still execute the
// established BR P5/P6 KO append hook. No native KO array is widened.

pushvar origin, base
origin 0x00154A10
dw 0x5320000F
pullvar base, origin
