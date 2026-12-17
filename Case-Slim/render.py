import vtk as v, math
from pathlib import Path
ren=v.vtkRenderer()
ren.SetBackground(.88,.91,.94)
ren.SetBackground2(.98,.98,.97)
ren.GradientBackgroundOn()
window=v.vtkRenderWindow()
window.SetOffScreenRendering(1)
window.SetSize(1360,900)
window.AddRenderer(ren)
def mesh(src,color,trans,texture=None):
    mapper=v.vtkPolyDataMapper()
    mapper.SetInputConnection(src.GetOutputPort())
    actor=v.vtkActor()
    actor.SetMapper(mapper)
    actor.SetUserTransform(trans)
    actor.GetProperty().SetColor(color)
    actor.GetProperty().SetAmbient(.34)
    actor.GetProperty().SetDiffuse(.66)
    if texture:
        actor.SetTexture(texture)
        actor.GetProperty().LightingOff()
    else:
        actor.GetProperty().SetSpecular(.16)
        actor.GetProperty().SetSpecularPower(22)
    ren.AddActor(actor)
def stl(name,color,t):
    f=v.vtkSTLReader();f.SetFileName(name+'.stl')
    n=v.vtkPolyDataNormals();n.SetInputConnection(f.GetOutputPort());n.SetFeatureAngle(35)
    mesh(n,color,t)
def pos():
    t=v.vtkTransform()
    t.Translate(0,9,5+22.2*math.sin(math.radians(25)))
    t.RotateX(-115)
    t.Translate(0,-23,0)
    t.RotateZ(180)
    return t
stl('01-Slim-Bezel',(.135,.215,.245),pos())
t=pos();t.Translate(0,0,22.2);t.RotateX(180)
stl('02-Slim-Back',(.135,.215,.245),t)
t=v.vtkTransform();t.RotateY(-90);t.Translate(0,0,-33)
stl('03-Slim-Stand-25deg',(.075,.105,.125),t)
def plate(w,h,z,color,tex=None):
    f=v.vtkPlaneSource()
    f.SetOrigin(w/2,-h/2,z);f.SetPoint1(-w/2,-h/2,z);f.SetPoint2(w/2,h/2,z)
    mesh(f,color,pos(),tex)
plate(81.9,37.9,2.15,(.79,.80,.77))
r=v.vtkPNGReader();r.SetFileName('Display-sample.png')
tex=v.vtkTexture();tex.SetInputConnection(r.GetOutputPort());tex.InterpolateOff()
plate(66.89,29.05,2.12,(.85,.865,.84),tex)
cam=ren.GetActiveCamera()
cam.SetPosition(92,-205,120);cam.SetFocalPoint(0,27,27);cam.SetViewUp(0,0,1)
cam.ParallelProjectionOn();cam.SetParallelScale(42)
ren.ResetCameraClippingRange()
window.Render()
f=v.vtkWindowToImageFilter();f.SetInput(window);f.Update()
w=v.vtkPNGWriter();w.SetFileName('Preview.png');w.SetInputConnection(f.GetOutputPort());w.Write()


