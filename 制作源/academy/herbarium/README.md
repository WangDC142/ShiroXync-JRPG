# 风铃渡药草铺 Blender 版
Windford_Herbal.blend 是可编辑源，药房陈设按 Godot 节点分组，物体 socket 属性绑定原节点。Existing shell 集合仅供对位，含原游戏地面、圆窗、猫和账簿的静态参考，不导出。编辑网格时保留材质的 tone、family 和物体 socket。木材 UV 密度为每单位 74.4 纹素。
从工程根目录使用 Blender 5.3 后台打开该文件并运行同目录 export_bpy.py，得到单独陈设 GLB 和带顶点遮蔽、材质编号及实际 UV 的 herbal.meshbin 与 herbal.json。随后运行 Godot --headless --path . --script 制作源/academy/herbarium/install.gd，更新 地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal.scn。引擎使用 herbal_blender.gdshader 及 oak.png。GLB 为通用交换文件，游戏材质和烘焙遮蔽由专用导出路径传入。model.py 为首次构建记录，依赖工作区的原场景测量文件，正常修改直接使用 blend。验证在地图美术/work/herbal-blender-01。
