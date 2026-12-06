# 2×2 matrix product checksum

Read two rows of four signed integers, each encoding a 2×2 matrix in row-major order. Values bounded by 1000. Compute C=A B, output sum of C entries weighted by 1,2,3,4 in row-major order. The checksum is a scalar bridge to the existing harness, not full matrix output verification; fixtures exercise order, signs, identity and zero. This tiny workload measures expressiveness and startup rather than matrix throughput. A variable-size full-output matrix experiment is a future extension.
