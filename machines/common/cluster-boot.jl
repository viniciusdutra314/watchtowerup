import Distributed, LibGit2

origin = gethostname()
worker = only(filter(!=(origin), ["wt-devbox", "wt-devbox-gpu"]))

repo = LibGit2.with(LibGit2.workdir, LibGit2.GitRepoExt(pwd()))
project_relative = relpath(dirname(Base.active_project()), repo)


mount = joinpath(homedir(), "mnt",  origin, relpath(repo, homedir()))

# O comando passa pelo shell remoto; os caminhos podem ter espaços.
shquote(s) = "'" * replace(s, "'" => "'\"'\"'") * "'"
m = shquote(mount)
src = shquote("$origin:$repo")

run(`ssh $worker $("mkdir -p $m && (mountpoint -q $m || sshfs -o ro $src $m)")`)
pids = Distributed.addprocs([worker]; dir=joinpath(mount, project_relative), exeflags=`--project=. -t auto`)