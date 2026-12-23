#!/usr/bin/env bash
#
# 将 .md 文档复制为 -ai 版本，并把相对链接改写为
# https://raw.githubusercontent.com/cipologic/nicegui-okf/main 绝对路径，
# 链接目标中的 .md 文件名也加上 -ai 后缀。
#
# 支持的相对链接形式：
#   [text](foo.md)         纯文件名（相对于当前文件所在目录）
#   [text](./foo.md)       ./ 前缀
#   [text](../foo.md)      ../ 前缀
#   均可带 #anchor
# 绝对 URL、mailto:、#anchor 等保持不变。
#
# 用法：在仓库根目录执行  bash make_ai_docs.sh
# 可选：REPO_ROOT=... bash make_ai_docs.sh

set -euo pipefail

REPO_ROOT="${REPO_ROOT:-$(pwd)}"
BASE_URL="https://raw.githubusercontent.com/cipologic/nicegui-okf/main"

cd "$REPO_ROOT"

if [[ ! -d .git ]]; then
  echo "错误：$REPO_ROOT 不是 git 仓库根目录，请设置 REPO_ROOT 或在仓库根目录运行。" >&2
  exit 1
fi

find . -type f -name '*.md' ! -name '*-ai.md' -print0 |
while IFS= read -r -d '' file; do
  rel="${file#./}"
  dir="$(dirname "$rel")"
  base="$(basename "$rel" .md)"

  if [[ "$dir" == "." ]]; then
    out="${base}-ai.md"
    rel_dir=""
  else
    out="${dir}/${base}-ai.md"
    rel_dir="$dir"
  fi

  cp "$file" "$out"

  BASE_URL="$BASE_URL" REL_DIR="$rel_dir" perl -i -pe '
    my $base    = $ENV{BASE_URL};
    my $rel_dir = $ENV{REL_DIR};

    s{
      (\]\()                                  # ](
      (
        (?:\.{1,2}/)?                         # 可选 ./ 或 ../
        [^)\s#]+\.md                          # 路径主体，必须是 .md 结尾
        (?:\#[^)\s]*)?                        # 可选锚点
      )
      (\))                                    # )
    }{
      my ($pre, $target, $post) = ($1, $2, $3);

      # 拆分锚点
      my ($path, $anchor) = split(/#/, $target, 2);
      $anchor = defined $anchor ? "#$anchor" : "";

      # 解析为相对仓库根的路径
      my @parts = $rel_dir eq "" ? () : split(m{/}, $rel_dir);
      my $rest = $path;

      # 处理前导 ./ 和 ../（可组合出现）
      while (1) {
        if ($rest =~ s{^\./}{}) {
          next;
        } elsif ($rest =~ s{^\.\./}{}) {
          pop @parts if @parts;
          next;
        }
        last;
      }

      push @parts, $rest if length $rest;
      my $resolved = join("/", @parts);

      # 给最后的 .md 文件名加 -ai 后缀
      $resolved =~ s{(^|/)([^/]+)\.md$}{$1$2-ai.md};

      # 规范化
      $resolved =~ s{//+}{/}g;
      $resolved =~ s{^\./}{};

      "${pre}${base}/${resolved}${anchor}${post}"
    }gex;
  ' "$out"

  echo "生成: $out"
done

echo "完成。"