# --- Input ---

name: String = BindInput("Muti_Ctrl")

# setting
driven: String = BindInput("")
driver: String = BindInput("main_ctrl")

# If parent is "", use the guide parent
parent: String = BindInput("")

# If guide doesn't exist, create the controller at the original position.
guide: String = BindInput(
    "",
    preset = "tags",
)

promoteT: Bool = BindInput(False)
promoteR: Bool = BindInput(True)
promoteS: Bool = BindInput(False)

promote_dict: Dict = {
    "t": promoteT,
    "r": promoteR,
    "s": promoteS,
}

addToFolder(
    "Setting",
    [
        driven,
        driver,
        parent,
        guide,
        promoteT,
        promoteR,
        promoteS,
    ],
)
# weight
uniformWeight: Bool = BindInput(True)

# Maps the distance from the controller to the corresponding control weight.
weight: FloatRamp = BindInput(
    FloatRamp(
        basis = ["Linear", "Linear"],
        keys = [0.0, 1.0],
        values = [1.0, 0.0],
    ),
    preset_kwargs = {"hide_when": "{uniformWeight == 0}"},
)

weightT: FloatRamp = BindInput(
    FloatRamp(
        basis = ["Linear", "Linear"],
        keys = [0.0, 1.0],
        values = [1.0, 0.0],
    ),
    preset_kwargs = {
        "hide_when": "{uniformWeight == 1}",
    },
)

weightR: FloatRamp = BindInput(
    FloatRamp(
        basis = ["Linear", "Linear"],
        keys = [0.0, 1.0],
        values = [1.0, 0.0],
    ),
    preset_kwargs = {
        "hide_when": "{uniformWeight == 1}",
    },
)

weightS: FloatRamp = BindInput(
    FloatRamp(
        basis = ["Linear", "Linear"],
        keys = [0.0, 1.0],
        values = [1.0, 0.0],
    ),
    preset_kwargs = {
        "hide_when": "{uniformWeight == 1}",
    },
)

addToFolder(
    "Weight",
    [
        uniformWeight,
        weight,
        weightT,
        weightR,
        weightS,
    ],
)

# shape
ctrlShape: String = BindInput("ball", preset = "controlshapes")
color: Vector3 = BindInput((1.0, 0.0, 0.0), preset = "color")
t: Vector3 = BindInput((0.0, 0.0, 0.0))
r: Vector3 = BindInput((0.0, 0.0, 0.0))
s: Vector3 = BindInput((0.5, 0.5, 0.5))

addToFolder("Shape", [ctrlShape, color, t, r, s])


# --- Function ---


# get the joint rest position
def getPostion(
    joint: ApexNodeID,
    graph: ApexGraphHandle
) -> Vector3:
    ref_graph = apex.graph.compile(graph, True)
    graph, joint, rest_xform = apex.component.GetRestTransform(
        graph,
        joint,
        ref_graph,
    )

    rest_pos4 = Vector4(0.0, 0.0, 0.0, 1.0) * rest_xform
    rest_pos = Vector3(
        rest_pos4[0],
        rest_pos4[1],
        rest_pos4[2],
    )

    return rest_pos


# --- Logic ---

# get driven_joints
driven_array = apex.string.split(driven, " ")
driven_joints: ApexNodeIDArray = []
for driven_slice in driven_array:
    if driven_slice != "":
        nodes_temp = graph.matchNodes(driven_slice)
        apex.array.extend(driven_joints, nodes_temp)

# create ctrl joint
graph, ctrl_joint = apex.graph.findOrAddNode(graph, driver, "TransformObject")

# move to guide pos
if guide != "":
    guide_joint: ApexNodeID = apex.graph.findNode(graph, guide)
    if apex.graph.isValidID(graph, guide_joint):
        ref_graph = apex.graph.compile(graph, True)
        graph, joint, guide_rest = apex.component.GetRestTransform(
            graph,
            guide_joint,
            ref_graph,
        )
        apex.graph.updateNodeParms(graph, ctrl_joint, {"restlocal": guide_rest}, False)

# set parent
parent_joint: ApexNodeID
if parent != "":
    parent_joint = apex.graph.findNode(graph, parent)

if not apex.graph.isValidID(graph, parent_joint) and apex.graph.isValidID(graph, guide_joint):
    parent_joint = apex.graphutils.nodeParent(graph, guide_joint)

if apex.graph.isValidID(graph, parent_joint):
    apex.component.setTransformParent(graph, ctrl_joint, parent_joint, ref_graph)

# config ctrl joint
graph, ctrl_joint = apex.graph.setNodeTag(graph, ctrl_joint, name)
graph, ctrl_joint = apex.component.updateControls(
    graph,
    ctrl_joint,
    ctrlShape,
    color,
    t,
    r,
    s,
)

# promote ctrl joint R T S
for trs in promote_dict.Keys():
    if promote_dict[trs]:
        graph.promoteNodeInput(
            ctrl_joint,
            trs,
            parmname = f"{driver}_{trs}",
        )

# get ctrl joint postion
ctrl_rest_pos = getPostion(ctrl_joint, graph)

# Obtain the position of each joint
# and cache the distance between the joint and the controller.
distances: FloatArray = []
max_distance: Float = 0.0
for joint in driven_joints:
    joint_rest_pos = getPostion(joint, graph)

    distance: Float = length((joint_rest_pos - ctrl_rest_pos))
    distances.append(distance)

if len(distances) > 0:
    max_distance = apex.array.max(distances)

# Calculate the blend form distances
i = 0
for joint in driven_joints:
    ratio: Float
    if max_distance == 0.0:
        ratio = 1.0
    else:
        ratio = distances[i] / max_distance
    i += 1

    for trs in promote_dict.Keys():
        if promote_dict[trs]:
            # get blend from weight ramp
            blend: Float = 0.0
            if uniformWeight:
                blend = RampLookup(weight, ratio)
            else:
                if trs == "t":
                    blend = RampLookup(weightT, ratio)
                elif trs == "r":
                    blend = RampLookup(weightR, ratio)
                else:
                    blend = RampLookup(weightS, ratio)

            if blend != 0.0:
                joint_name: String = apex.graphutils.NodeName(graph, joint)

                # create build node
                build_node = graph.FindOrAddNode(
                    f"{joint_name}_build", "transform::Build"
                )
                graph, _ = apex.graph.setNodeTag(graph, build_node, name)

                # create parm node
                parm_name: String
                if uniformWeight:
                    parm_name = f"{joint_name}_bl"
                else:
                    parm_name = f"{joint_name}_bl{trs}"

                parm_node = graph.FindOrAddNode(parm_name, "Null<Float>")
                parm_node.setParms({"value": blend})
                graph, _ = apex.graph.setNodeTag(graph, parm_node, name)

                # create multiply
                mult_node = graph.addNode(
                    f"{joint_name}_{trs}_mult", "Multiply<Vector3,Float>"
                )
                graph, _ = apex.graph.setNodeTag(graph, mult_node, name)

                # connect
                graph.addWire(build_node, "m", joint, "local")
                graph.addWire(ctrl_joint, trs, mult_node, "a")
                graph.addWire(parm_node, "value", mult_node, "b")
                graph.addWire(mult_node, "result", build_node, trs)
