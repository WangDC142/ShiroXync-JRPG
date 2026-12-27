"""Refresh the texture swatches without replacing the hand-edited campaign shaders or cutaway logic."""
from pathlib import Path
g=Path(__file__).resolve().parents[2]
n=g/'地图/雪钟镇/永冬山城'
p=n/'材质'
f=n/'painted_style.gd'
style=f.read_text('utf8')
start=style.index('const SWATCH={\n')+len('const SWATCH={\n')
end=style.index('\n}',start)+1
prefix=''
groups=[
('wind_snow',3.1,.94,'Powder:f6f8ff HardSnow:c9d9e5 Snow:f3f7ff Frost:cddfea Hoar:a4c8d7'),
('hearth_setts',3.,.96,'Path:ac9987 Kerb:80787a Slab:b5a79c Under:505360'),
('deep_ice',4.3,.80,'Ice:49a2b8 Crystal:c6e5f4 ClearGlass:83ccd9 VaultGlass:89c1d5'),
('ashlar',2.12,.96,'Stone:958f8b Arch:beb7ac CutStone:878594 Flint:827c78 BlueRock:506071 Rock:616b76 Cliff:6d7480 Cap:bfb4a3'),
('chalk',2.6,.85,'Lime:eed7ad Plaster:ead6b5 Inside:e8cba2 Milk:e3d9ba Enamel:f8e6b7 Fold:ffe7c6'),
('shingle',2.22,.99,'Slate:284960 Roof:2f5364 Frame:35455a Shadow:282331 Reveal:463331'),
('larch',2.15,.97,'Wood:ad6c42 LightWood:c88d58 Timber:75482f Oak:704328 Beam:52322a Panel:b8744b Floor:b97d50 Joint:69432d Post:71452e Rope:9f774d Bark:614238 Branch:704536'),
('oxblood',2.16,.9,'Banner:b33d30 Blossom:f87169'),
('brass',1.75,.7,'Golden:f2bc55 Bronze:ad6c36 Brass:c48a42 Copper:ce6f36 Glow:f2b34c Etch:68412c'),
('rivets',2.38,.55,'Metal:3e4148 Iron:32343e Lead:434b5a Wire:493a35 Recess:28202a'),
('wash',1.81,.62,'Fir:204c49 Pine:225248 Leaf:39754d Sage:71a754 Sprout:a7c854'),
('glass',1.91,.60,'Pane:3d6c83 Glass:528492')]
# Match diffuse response in the project's Compatibility renderer.
from PIL import Image,ImageStat
for name,span,detail,items in groups:
 path=p/'纹理'/(name+'.png')
 if not path.exists():path=next((g/'地图/公共资源/贴图').rglob(name+'.png'))
 avg=[max(.08,x/255) for x in ImageStat.Stat(Image.open(path).convert('RGB')).mean]
 for pair in items.split():
  tag,color=pair.split(':')
  prefix+='"%s":["%s","%s",%s,%s,Vector3(%.4f,%.4f,%.4f)],\n'%(tag,name,color,span,detail,*avg)
f.write_text(style[:start]+prefix+style[end:],encoding='utf8',newline='\n')
