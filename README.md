# dotfiles

# セットアップ
1. 本リポジトリをクローン
```
git clone git@github.com/ohikouta/dotfiles.git ~/.config
```

2. submodule(nvim)を取得
```
cd ~/.config && git submodule update --init --recursive
```

3. nvimの更新手順
nvimのリポをpullすると、親リポにdiffが出るので、コミットする
```
cd ~/.config/nvim && git pull
```
```
git add nvim && git commit
```

# EC2（Amazon Linux 2023、aarch64）のセットアップ
1. 本リポジトリを `~/.config` にクローンして、サブモジュールを取得する（上の手順 1、2）
2. セットアップスクリプトを実行する。何度実行しても同じ結果になる
```
bash ~/.config/setup/ec2.sh
```
3. 終了時に表示される、手で行う操作（`gh auth login`、`codex login --device-auth` など）を行う
