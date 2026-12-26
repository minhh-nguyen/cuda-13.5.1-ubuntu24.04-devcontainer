// Intentionally wrong: reverses each block through shared memory without a
// barrier. Run `cuda4cpu-check examples/bugs/missing-barrier.cu` to see it reported.
#include <cstdio>

#include <cuda_runtime.h>

constexpr int THREADS_PER_BLOCK = 64;

__global__ void reverse_block(int *values) {
    __shared__ int block_values[THREADS_PER_BLOCK];
    block_values[threadIdx.x] = values[threadIdx.x];
    // Bug: __syncthreads() belongs here. The mirrored thread may not have written yet.
    values[threadIdx.x] = block_values[blockDim.x - 1 - threadIdx.x];
}

int main() {
    int host_values[THREADS_PER_BLOCK];
    for (int element = 0; element < THREADS_PER_BLOCK; ++element) {
        host_values[element] = element;
    }

    int *device_values = nullptr;
    cudaMalloc(&device_values, sizeof(host_values));
    cudaMemcpy(device_values, host_values, sizeof(host_values), cudaMemcpyHostToDevice);
    reverse_block<<<1, THREADS_PER_BLOCK>>>(device_values);
    cudaMemcpy(host_values, device_values, sizeof(host_values), cudaMemcpyDeviceToHost);
    cudaFree(device_values);

    int wrong_count = 0;
    for (int element = 0; element < THREADS_PER_BLOCK; ++element) {
        wrong_count += host_values[element] != THREADS_PER_BLOCK - 1 - element;
    }
    printf("missing barrier: %d wrong of %d\n", wrong_count, THREADS_PER_BLOCK);
    return wrong_count == 0 ? 0 : 1;
}
