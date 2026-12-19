"""Pico-ePaper 2.9 desk enclosure. Millimetres. Run with cadquery and trimesh."""
import cadquery as cq, math, trimesh
from pathlib import Path
from cadquery import exporters
W,H=90,46
IW,IH=83.2,39.2
DEPTH=20.0
BOARD_GAP=4.0
FACE=2.0
CAP=2.2
GAP=.32
T=DEPTH+CAP
A=25
def rounded(w,h,z,r,base=0):
    return cq.Workplane("XY",origin=(0,0,base)).rect(w,h).extrude(z).edges("|Z").fillet(r)
def block(x,y,z,w,h,d):
    return cq.Workplane("XY",origin=(x,y,z)).rect(w,h).extrude(d)
def save(s,name):
    assert s.val().isValid() and len(s.solids().vals())==1
    path=name+'.stl'
    exporters.export(s,path,tolerance=.025,angularTolerance=.1)
    m=trimesh.load(path)
    assert m.is_volume and m.is_watertight and len(m.split())==1
    print(name,m.extents.round(2),round(m.volume/1000,2),'cc')
body=rounded(W,H,DEPTH,4).edges('<Z').fillet(1.1)
body=body.cut(rounded(IW,IH,DEPTH,0.75,FACE))
body=body.cut(rounded(79.8,34.4,FACE+2,1.35,-1))
# Side channels open to the back, allowing the plug to be inserted before closing.
for side in (-1,1):
    tool=block(44*side,0,5.4,10,19,DEPTH)
    tool=tool.edges('|X and <Z').fillet(2)
    body=body.cut(tool)
# Four release windows through the long walls. Bridge spans 7 mm.
for x in (-9,9):
    for side in (-1,1):
        slot=block(x,side*21,DEPTH-13.6,7,6,3.2).edges('|Y').fillet(.4)
        body=body.cut(slot)
save(body,'01-Slim-Bezel')

lid=rounded(W,H,CAP,4,DEPTH).edges('>Z').fillet(.85)
# Segmented locating lips, with a lead-in and room for printer variation.
for s in (-1,1):
    for x in (-26,26):
        lip=block(x,s*(IH/2-GAP-1),DEPTH-5,22,2,5.2).edges('<Z').chamfer(.45)
        lid=lid.union(lip)
    for y in (-14.5,14.5):
        lid=lid.union(block(s*(IW/2-GAP-1),y,DEPTH-5,2,6,5.2).edges('<Z').chamfer(.45))
    # Rails sit behind bare PCB margins, away from the header strips.
    for x in (-21,21):
        lid=lid.union(block(x,16.8*s,FACE+BOARD_GAP,12,2.6,DEPTH-FACE-BOARD_GAP+.2).edges('|Z').fillet(.65))
for x in range(-24,25,6):
    lid=lid.cut(rounded(2.6,16,5,1.29,DEPTH-1).translate((x,1,0)))
# PETG cantilevers. Coordinates are outward from centre and down from lid.
# A shallow release shoulder catches 0.55 mm of wall after the ramp clears.
profile=[(17.2,-.1),(19.25,-.1),(19.25,10.6),(20.15,10.95),
         (20.15,11.35),(19.25,13),(18.05,13),(18.05,.75)]
for x in (-9,9):
    arm=cq.Workplane('YZ',origin=(x-3,0,DEPTH)).polyline(
        [(y,-d) for y,d in profile]).close().extrude(6)
    arm=arm.edges(cq.selectors.NearestToPointSelector((x,18.05,DEPTH-.75))).fillet(1.2)
    lid=lid.union(arm).union(arm.mirror('XZ'))
# Single snap test, same dimensions for both cases. Print the two pieces apart.
section=block(9,19,DEPTH-14.8,10,8.4,18)
wall=body.intersect(section).translate((-9,-21.3,14.8-DEPTH))
tab=lid.intersect(section).rotate((0,0,0),(1,0,0),180).translate((-9,19,T))
for part in (wall,tab):
    assert part.val().isValid()
exporters.export(wall.union(tab.translate((0,11,0))),'Snap-test.stl')
coupon=trimesh.load('Snap-test.stl')
assert coupon.is_volume and len(coupon.split())==2
# A fully depressed hook must clear the inner wall and the centre stack.
assert 20.15-.75 < IH/2 and 18.05-.75 > 11
save(lid.rotate((0,0,0),(1,0,0),180).translate((0,0,T)),'02-Slim-Back')
def stand(angle):
    c=math.cos(math.radians(angle)); s=math.sin(math.radians(angle))
    def p(u,v): return (9+u*c+v*s,5+T*s-u*s+v*c)
    front=-.38; back=T+.38
    outline=[(0,0),(54,0),(54,3.6),p(back+4,17),p(back,17),p(back,0),p(front,0),p(front,3.7),p(front-3.5,3.7),(0,4)]
    foot=cq.Workplane('YZ',origin=(-33,0,0)).polyline(outline).close().extrude(66)
    # Round exterior profile only. Square interior corners locate the shell.
    for index,r in [(0,1.1),(1,1.1),(2,1.0),(3,1.5),(4,.75),(7,.7),(8,1.2),(9,1)]:
        y,z=outline[index]
        foot=foot.edges(cq.selectors.NearestToPointSelector((0,y,z))).fillet(r)
    foot=foot.faces('>X or <X').edges().chamfer(.35)
    # CAD z points into the enclosure. Map positive screen height up and z to rear.
    def installed(o):
        return o.rotate((0,0,0),(0,0,1),180).translate((0,-H/2,0)).rotate((0,0,0),(1,0,0),-90-angle).translate((0,9,5+T*s))
    return foot,installed
for angle in (A,15,35):
    base,pose=stand(angle)
    save(base.rotate((0,0,0),(0,1,0),90).translate((0,0,33)),'03-Slim-Stand-%ddeg'%angle)
    for part in (body,lid):
        assert base.val().intersect(pose(part).val()).Volume()<.01
    if angle==A:
        ass=cq.Assembly()
        for part,name,color in [(pose(body),'Bezel','slategray'),(pose(lid),'Cover','slategray'),(base,'Stand','black')]:
            ass.add(part,name=name,color=cq.Color(color))
        ass.export('Slim-display.step')
assert body.val().intersect(lid.val()).Volume()<.01


# Nominal electronics envelopes. Check the board and centre stack separately.
board=block(0,0,FACE,82,38,BOARD_GAP)
stack=block(0,0,FACE+BOARD_GAP,52,22,DEPTH-FACE-BOARD_GAP)
for envelope in (board,stack):
    for part in (body,lid):
        assert part.val().intersect(envelope.val()).Volume()<.001
# Reuse an original stand by filling the space behind the thinner enclosure.
shim=block(0,0,0,64,16,5).edges('|Z').fillet(1)
save(shim,'Original-stand-spacer')
for angle in (15,25,35):
    T=27.2
    original,original_pose=stand(angle)
    installed_shim=original_pose(shim.translate((0,-15,22.2)))
    for part in (original,original_pose(body),original_pose(lid)):
        assert part.val().intersect(installed_shim.val()).Volume()<.001
