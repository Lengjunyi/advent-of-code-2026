// Each directed path state carries a successor and the smallest ID seen so far.
// One jump doubles the distance covered.
func.func @jump(%next: tensor<1xNxi32>, %low: tensor<1xNx1xi32>) -> (tensor<1xNxi32>, tensor<1xNx1xi32>) {
  %table = tensor.expand_shape %next [[0], [1, 2]] output_shape [1, N, 1] : tensor<1xNxi32> into tensor<1xNx1xi32>
  %far = "tosa.gather"(%table, %next) : (tensor<1xNx1xi32>, tensor<1xNxi32>) -> tensor<1xNx1xi32>
  %ids = "tosa.gather"(%low, %next) : (tensor<1xNx1xi32>, tensor<1xNxi32>) -> tensor<1xNx1xi32>
  %min = tosa.minimum %low, %ids : (tensor<1xNx1xi32>, tensor<1xNx1xi32>) -> tensor<1xNx1xi32>
  %jump = tensor.collapse_shape %far [[0], [1, 2]] : tensor<1xNx1xi32> into tensor<1xNxi32>
  return %jump, %min : tensor<1xNxi32>, tensor<1xNx1xi32>
}
