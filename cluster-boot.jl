#Small little hack to setup Distributed.jl to work 
#on my containers, it uses sshfs to mount a readonly shared
#checkout of the Git repository and instantiate the julia environment  
import Distributed, LibGit2

origin = gethostname()
worker = only(filter(!=(origin), ["wt-devbox", "wt-devbox-gpu"]))

repo = LibGit2.with(LibGit2.workdir, LibGit2.GitRepoExt(pwd()))
project_relative = relpath(dirname(Base.active_project()), repo)


mount = joinpath(homedir(), "mnt",  origin, relpath(repo, homedir()))

m = Base.shell_escape_posixly(mount)
src = Base.shell_escape_posixly("$origin:$repo")

function remote_threads(args)
    isempty(args) && return "auto"
    arg = only(args)
    startswith(arg, "--remote-threads=") || error("Use --remote-threads=N ou --remote-threads=auto")
    return split(arg, '='; limit=2)[2]
end

run(`ssh $worker $("mkdir -p $m && (mountpoint -q $m || sshfs -o ro,BatchMode=yes,ConnectTimeout=5,ssh_command=/usr/bin/ssh  $src $m)")`)
pids = Distributed.addprocs([worker]; dir=joinpath(mount, project_relative), exeflags=`--project=. --threads=$(remote_threads(ARGS))`)

Distributed.@everywhere pids begin
    import Pkg
    Pkg.instantiate()
end