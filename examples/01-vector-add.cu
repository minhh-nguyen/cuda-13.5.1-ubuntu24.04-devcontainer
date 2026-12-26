// One thread per element: the smallest complete CUDA program.
#include <cstdio>
#include <vector>

#include <cuda_runtime.h>

__global__ void add_vectors(const float *left, const float *right, float *sum, int element_count) {
    int element = blockIdx.x * blockDim.x + threadIdx.x;
    // The last block can have more threads than there are elements left.
    if (element < element_count) {
        sum[element] = left[element] + right[element];
    }
}

int main() {
    const int element_count = 1000;
    const int threads_per_block = 256;
    const size_t byte_count = element_count * sizeof(float);

    std::vector<float> host_left(element_count), host_right(element_count), host_sum(element_count);
    for (int element = 0; element < element_count; ++element) {
        host_left[element] = static_cast<float>(element);
        host_right[element] = static_cast<float>(2 * element);
    }

    float *device_left = nullptr, *device_right = nullptr, *device_sum = nullptr;
    cudaMalloc(&device_left, byte_count);
    cudaMalloc(&device_right, byte_count);
    cudaMalloc(&device_sum, byte_count);
    cudaMemcpy(device_left, host_left.data(), byte_count, cudaMemcpyHostToDevice);
    cudaMemcpy(device_right, host_right.data(), byte_count, cudaMemcpyHostToDevice);

    // Round up, so that a partly filled last block still runs.
    const int block_count = (element_count + threads_per_block - 1) / threads_per_block;
    add_vectors<<<block_count, threads_per_block>>>(device_left, device_right, device_sum, element_count);
    cudaMemcpy(host_sum.data(), device_sum, byte_count, cudaMemcpyDeviceToHost);

    int wrong_count = 0;
    for (int element = 0; element < element_count; ++element) {
        wrong_count += host_sum[element] != static_cast<float>(3 * element);
    }

    cudaFree(device_left);
    cudaFree(device_right);
    cudaFree(device_sum);

    printf("vector add: %d wrong of %d\n", wrong_count, element_count);
    return wrong_count == 0 ? 0 : 1;
}
