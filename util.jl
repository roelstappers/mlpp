
"""
Given an abitrary matrix splits into ensemble mean, std and Perturbation matrix
`ensind`  is the index for the ensemble dimension
Given an array splits into ensemble mean, std and perturbation matrix
ensind is the index for the ensemble dimension
    X, m, stdd = splitstdmean(fld,ensind=3)
"""
function splitstdmean(fld::Array{T}; ensind=3) where T    
    
    # number of members 
    nmbrs = size(fld)[ensind]

    m = mean(fld,dims=ensind)
    stdd = std(fld,dims=ensind)
    X = (fld .- m)./(stdd*(sqrt(T(nmbrs-1))))
    
    return X, m[:,:,1], stdd[:,:,1]
end 


function XY(X::Array{T,3},Y::Vector{T}) where T 
    @tensor  out[x,y] :=  X[x,y,m]*Y[m]
    return out
end
