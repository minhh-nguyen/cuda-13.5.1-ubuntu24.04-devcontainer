// Sum an array: shared memory inside a block, one atomic per block.
#include <cstdio>
#include <cuda_runtime.h>
#include <vector>

constexpr int THREADS_PER_BLOCK = 128; // a power of two, for the tree reduction

__global__ void sum_elements(const int* values, int element_count, int* total) {
    __shared__ int partial_sums[THREADS_PER_BLOCK];

    // Each thread adds every element it owns, THREADS_PER_BLOCK * gridDim.x apart.
    int thread_sum   = 0;
    const int stride = blockDim.x * gridDim.x;
    for (int element = blockIdx.x * blockDim.x + threadIdx.x; element < element_count; element += stride) {
        thread_sum += values[element];
    }
    partial_sums[threadIdx.x] = thread_sum;

    // Halve the number of partial sums in each round. The barrier makes every
    // thread of the block finish writing before any thread reads the next round.
    for (int half = blockDim.x / 2; half > 0; half /= 2) {
        __syncthreads();
        if (threadIdx.x < half) {
            partial_sums[threadIdx.x] += partial_sums[threadIdx.x + half];
        }
    }

    // Only thread 0 holds the block's sum. Blocks run in any order: use an atomic.
    if (threadIdx.x == 0) {
        atomicAdd(total, partial_sums[0]);
    }
}

int main() {
    const int element_count = 100000;
    const int block_count   = 16;

    std::vector<int> host_values(element_count);
    int expected_total = 0;
    for (int element = 0; element < element_count; ++element) {
        host_values[element] = element % 7;
        expected_total += host_values[element];
    }

    int *device_values = nullptr, *device_total = nullptr;
    cudaMalloc(&device_values, element_count * sizeof(int));
    cudaMalloc(&device_total, sizeof(int));
    cudaMemcpy(device_values, host_values.data(), element_count * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemset(device_total, 0, sizeof(int));

    sum_elements<<<block_count, THREADS_PER_BLOCK>>>(device_values, element_count, device_total);

    int total = 0;
    cudaMemcpy(&total, device_total, sizeof(int), cudaMemcpyDeviceToHost);
    cudaFree(device_values);
    cudaFree(device_total);

    printf("block reduction: got %d, expected %d\n", total, expected_total);
    return total == expected_total ? 0 : 1;
}
