// H and W include a one-cell border of blocked tiles.
func.func @solve(%start: tensor<1xHxWx7xf32>, %ports: tensor<8x1x1x7xf32>, %neighbors: tensor<7x3x3x8xf32>) -> tensor<1xHxWx7xf32> {
  %zero = arith.constant dense<0.0> : tensor<1xf32>
  %bias8 = arith.constant dense<0.0> : tensor<8xf32>
  %bias7 = arith.constant dense<[0.,0.,0.,0.,0.,0.,4.]> : tensor<7xf32>
  %none = arith.constant dense<0.0> : tensor<1x1x1x1xf32>
  %four = arith.constant dense<4.0> : tensor<1x1x1x1xf32>
  %yes = arith.constant dense<true> : tensor<i1>
  %result:2 = "tosa.while_loop"(%start, %yes) ({
  ^bb0(%state: tensor<1xHxWx7xf32>, %changed: tensor<i1>):
    "tosa.yield"(%changed) : (tensor<i1>) -> ()
  }, {
  ^bb0(%state: tensor<1xHxWx7xf32>, %changed: tensor<i1>):
    %counts = "tosa.conv2d"(%state,%ports,%bias8,%zero,%zero) <{acc_type=f32,pad=array<i64:0,0,0,0>,stride=array<i64:1,1>,dilation=array<i64:1,1>}> : (tensor<1xHxWx7xf32>,tensor<8x1x1x7xf32>,tensor<8xf32>,tensor<1xf32>,tensor<1xf32>) -> tensor<1xHxWx8xf32>
    %possible = tosa.greater %counts, %none : (tensor<1xHxWx8xf32>, tensor<1x1x1x1xf32>) -> tensor<1xHxWx8xi1>
    %support = tosa.cast %possible : (tensor<1xHxWx8xi1>) -> tensor<1xHxWx8xf32>
    %votes = "tosa.conv2d"(%support,%neighbors,%bias7,%zero,%zero) <{acc_type=f32,pad=array<i64:1,1,1,1>,stride=array<i64:1,1>,dilation=array<i64:1,1>}> : (tensor<1xHxWx8xf32>,tensor<7x3x3x8xf32>,tensor<7xf32>,tensor<1xf32>,tensor<1xf32>) -> tensor<1xHxWx7xf32>
    %valid = tosa.equal %votes, %four : (tensor<1xHxWx7xf32>,tensor<1x1x1x1xf32>) -> tensor<1xHxWx7xi1>
    %mask = tosa.cast %valid : (tensor<1xHxWx7xi1>) -> tensor<1xHxWx7xf32>
    %next = tosa.minimum %state, %mask : (tensor<1xHxWx7xf32>,tensor<1xHxWx7xf32>) -> tensor<1xHxWx7xf32>
    %diff = tosa.greater %state, %next : (tensor<1xHxWx7xf32>,tensor<1xHxWx7xf32>) -> tensor<1xHxWx7xi1>
    %a = "tosa.reduce_any"(%diff) <{axis=3:i32}> : (tensor<1xHxWx7xi1>) -> tensor<1xHxWx1xi1>
    %b = "tosa.reduce_any"(%a) <{axis=2:i32}> : (tensor<1xHxWx1xi1>) -> tensor<1xHx1x1xi1>
    %c = "tosa.reduce_any"(%b) <{axis=1:i32}> : (tensor<1xHx1x1xi1>) -> tensor<1x1x1x1xi1>
    %again = tensor.collapse_shape %c [] : tensor<1x1x1x1xi1> into tensor<i1>
    "tosa.yield"(%next,%again) : (tensor<1xHxWx7xf32>,tensor<i1>) -> ()
  }) : (tensor<1xHxWx7xf32>,tensor<i1>) -> (tensor<1xHxWx7xf32>,tensor<i1>)
  return %result#0 : tensor<1xHxWx7xf32>
}
