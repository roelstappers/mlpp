
using NCDatasets, Statistics, GLMakie, TensorOperations
include("util.jl")
include("events.jl")

##
file="/home/roels/data/valerie_ens/concatenatedmembers.nc"
ds= NCDataset(file)
ens = nomissing(ds["SURFPRESSION"][:,:,:])

# ----------------------------------------
X, meanfld, stdfld =  splitstdmean(ens)

lat  = Observable(140)  
lon  = Observable(140) 
sigmao = Observable(1.0)

Yp = @lift X[$lon,$lat,:]  


outout(X,Y) = @tensor  out[x,y] :=  X[x,y,m]*Y[m]

color = @lift outout(X,$Yp) 

out = color 
inc = @lift stdfld.*$out  


fig = Figure() 
colormap=Reverse(:fire)
colormap=:Reds
colorrange=(0.6,1); colormap=:Reds # Reverse(:RdBu)
ax = Axis(fig[1:2,1:2])
plt = surface!(ax,out,color=color,colormap=colormap,colorrange=colorrange)
scatter!(ax,lon,lat,color=:green,markersize=20,overdraw=true)
cb = Colorbar(fig[3,1:2], plt, flipaxis=false,vertical=false)

deactivate_interaction!(ax, :scrollzoom)
deactivate_interaction!(ax, :rectanglezoom)
deactivate_interaction!(ax, :dragpan)


events_pointpicker(ax,lon,lat) 
events_scatterplot(ax,X,lon,lat)
hidedecorations!(ax)
tightlimits!(ax)

#axx = Axis3(fig[2,1])
#plt = surface!(axx,inc,colorrange=(-0.001,0.001), colormap= Reverse(:RdBu)) # colormap) # ,colorrange=colorrange)
#scatter!(axx,lon,lat,color=:green,markersize=20,overdraw=true)
# cb = Colorbar(fig[3,1], plt, flipaxis=false,vertical=false)



ax2 = Axis(fig[1,3],title="Mean" )
plt2 = heatmap!(ax2,meanfld)
scatter!(ax2,lon,lat,color=:green,markersize=20,overdraw=true)
hidedecorations!(ax2)
tightlimits!(ax2)
cb2 = Colorbar(fig[1,4], plt2) # , flipaxis=false,vertical=false)

ax3 = Axis(fig[2,3],title="std")
plt3 = surface!(ax3,stdfld)
scatter!(ax3,lon,lat,color=:green,markersize=20,overdraw=true)
hidedecorations!(ax3)
tightlimits!(ax3)
cb2 = Colorbar(fig[2,4], plt3) # , flipaxis=false,vertical=false)



linkaxes!(ax, ax2,ax3)


fig
wait(display(fig))
