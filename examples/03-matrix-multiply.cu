// Tiled matrix multiplication: each block computes one tile of the output and
// loads the input tiles into shared memory, so they are read from there.
#include <cstdio>
#include <vector>

#include <cuda_runtime.h>

constexpr int TILE_WIDTH = 16;

__global__ void multiply_matrices(const float *left, const float *right, float *product, int matrix_width) {
    __shared__ float left_tile[TILE_WIDTH][TILE_WIDTH];
    __shared__ float right_tile[TILE_WIDTH][TILE_WIDTH];

    const int row = blockIdx.y * TILE_WIDTH + threadIdx.y;
    const int column = blockIdx.x * TILE_WIDTH + threadIdx.x;
    float dot_product = 0.0f;

    for (int tile = 0; tile < matrix_width / TILE_WIDTH; ++tile) {
        left_tile[threadIdx.y][threadIdx.x] = left[row * matrix_width + tile * TILE_WIDTH + threadIdx.x];
        right_tile[threadIdx.y][threadIdx.x] = right[(tile * TILE_WIDTH + threadIdx.y) * matrix_width + column];
        __syncthreads(); // both tiles are complete

        for (int inner = 0; inner < TILE_WIDTH; ++inner) {
            dot_product += left_tile[threadIdx.y][inner] * right_tile[inner][threadIdx.x];
        }
        __syncthreads(); // nobody still reads the tiles before they are overwritten
    }
    product[row * matrix_width + column] = dot_product;
}

int main() {
    const int matrix_width = 128; // a multiple of TILE_WIDTH
    const int element_count = matrix_width * matrix_width;
    const size_t byte_count = element_count * sizeof(float);

    std::vector<float> host_left(element_count), host_right(element_count), host_product(element_count);
    for (int element = 0; element < element_count; ++element) {
        host_left[element] = static_cast<float>(element % 5);
        host_right[element] = static_cast<float>(element % 3);
    }

    float *device_left = nullptr, *device_right = nullptr, *device_product = nullptr;
    cudaMalloc(&device_left, byte_count);
    cudaMalloc(&device_right, byte_count);
    cudaMalloc(&device_product, byte_count);
    cudaMemcpy(device_left, host_left.data(), byte_count, cudaMemcpyHostToDevice);
    cudaMemcpy(device_right, host_right.data(), byte_count, cudaMemcpyHostToDevice);

    const dim3 grid(matrix_width / TILE_WIDTH, matrix_width / TILE_WIDTH);
    const dim3 block(TILE_WIDTH, TILE_WIDTH);
    multiply_matrices<<<grid, block>>>(device_left, device_right, device_product, matrix_width);
    cudaMemcpy(host_product.data(), device_product, byte_count, cudaMemcpyDeviceToHost);

    // Small integers stay exact in float, so the CPU result can be compared with ==.
    int wrong_count = 0;
    for (int row = 0; row < matrix_width; ++row) {
        for (int column = 0; column < matrix_width; ++column) {
            float expected = 0.0f;
            for (int inner = 0; inner < matrix_width; ++inner) {
                expected += host_left[row * matrix_width + inner] * host_right[inner * matrix_width + column];
            }
            wrong_count += host_product[row * matrix_width + column] != expected;
        }
    }

    cudaFree(device_left);
    cudaFree(device_right);
    cudaFree(device_product);

    printf("matrix multiply: %d wrong of %d\n", wrong_count, element_count);
    return wrong_count == 0 ? 0 : 1;
}
