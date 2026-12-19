def twice(value: Float):
    return value * 2.0

weight = BindInput(0.5)
result = twice(weight)
graph = ApexGraphHandle()
node = graph.addNode('ctrl', 'TransformObject')
BindOutput(result)

a = graph.addNode("a", "null")

a.parent()
