using Pkg

# Add General registry
println("📦 Adding General registry")
Pkg.Registry.add("General")

# Add Green registry
const REG_URL = "https://github.com/bhftbootcamp/Green.git"
println("📦 Adding custom registry: $REG_URL")
Pkg.Registry.add(RegistrySpec(; url = "https://github.com/bhftbootcamp/Green.git"))

cd("atra.jl") do
    Pkg.activate(".")
    Pkg.develop(path="atralab.jl")
    println("✅ atralab.jl installed in development mode for atra.jl")
end

Pkg.activate(".")
Pkg.develop(path="atra.jl")
println("✅ atra.jl installed in development mode for target project")
