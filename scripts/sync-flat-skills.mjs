// Preview existing flat installs. Apply only a reviewed, unchanged set of files.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { chmodSync, copyFileSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { ROOT } from './skills.mjs'

const [client, approved, ...extra] = process.argv.slice(2)
if (client && (!['codex', 'dsh'].includes(client) || !approved || extra.length)) {
  throw new Error('用法：sh scripts/sync-local-installs.sh [--apply codex|dsh <预览摘要>]')
}
const home = homedir()
const codex = resolve(process.env.CODEX_HOME || join(home, '.codex'), 'skills')
const dsh = resolve(process.env.DSH_HOME || join(home, '.dsh'), 'skills')
const manifest = JSON.parse(readFileSync(join(ROOT, 'skills/.claude-plugin/plugin.json')))
const names = new Set(manifest.skills.map(name => name.slice(2)))
const git = (...args) => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8' })
const paths = git('ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', 'skills')
  .split('\0').filter(file => names.has(file.split('/')[1])).sort()
const hash = data => createHash('sha256').update(data).digest('hex')
const stat = path => lstatSync(path, { throwIfNoEntry: false })

// Refuse linked files and directories. A link to this checkout already tracks the source.
function inspect(path) {
  const meta = stat(path)
  if (!meta) return null
  if (!meta.isFile() || meta.nlink !== 1 || realpathSync(path) !== path) {
    throw new Error(`需要人工核对链接或特殊文件：${path}`)
  }
  return { hash: hash(readFileSync(path)), mode: meta.mode & 0o777 }
}

function plan(target) {
  const changes = []
  const installed = new Set()
  for (const name of names) {
    const dir = join(target, name)
    const meta = stat(dir)
    if (!meta) continue
    if (meta.isSymbolicLink() && realpathSync(dir) === join(ROOT, 'skills', name)) continue
    if (!meta.isDirectory() || realpathSync(dir) !== dir) throw new Error(`请核对技能目录：${dir}`)
    if (inspect(join(dir, 'SKILL.md'))) installed.add(name)
  }
  for (const file of paths) {
    const [, name, ...parts] = file.split('/')
    if (!installed.has(name)) continue
    const key = join(name, ...parts)
    let folder = join(target, name)
    for (const part of parts.slice(0, -1)) {
      folder = join(folder, part)
      const meta = stat(folder)
      if (meta && !meta.isDirectory()) throw new Error(`请核对目标目录：${folder}`)
    }
    const before = inspect(join(target, key))
    const after = inspect(join(ROOT, file))
    if (!after) throw new Error(`缺少源文件：${file}`)
    if (before?.hash !== after.hash || before.mode !== after.mode) changes.push({ key, before, after })
  }
  return { target, version: manifest.version, installed: installed.size, changes }
}

function sync(label, dir) {
  const state = plan(dir)
  const digest = hash(JSON.stringify(state))
  console.log(`${label} · ${dir} · 目标版本 ${state.version} · ${state.installed} 个已安装技能 · ${state.changes.length} 个差异`)
  for (const item of state.changes) console.log(item.before ? '更新' : '新增', item.key)
  if (!approved) {
    if (state.changes.length) console.log(`${label} 预览摘要 ${digest}`)
    return
  }
  if (digest !== approved) throw new Error('差异与预览不一致，未同步。请重新核对。')
  if (!state.changes.length) return
  if (git('--no-optional-locks', 'status', '--porcelain', '--untracked-files=all', '--', 'skills').trim()) throw new Error('请从已提交且干净的技能目录同步。')

  const parent = join(home, '.gungnir', 'backups')
  mkdirSync(parent, { recursive: true, mode: 0o700 })
  if (realpathSync(parent) !== parent) throw new Error(`备份路径包含链接：${parent}`)
  const backup = mkdtempSync(join(parent, label + '-'))
  console.log('备份目录', backup)
  writeFileSync(join(backup, 'manifest.json'), JSON.stringify(state, null, 2))
  for (const { key, before } of state.changes) {
    if (!before) continue
    const saved = join(backup, key)
    mkdirSync(dirname(saved), { recursive: true })
    copyFileSync(join(dir, key), saved)
    if (inspect(saved).hash !== before.hash) throw new Error(`备份校验失败：${key}`)
  }
  if (hash(JSON.stringify(plan(dir))) !== digest) throw new Error('备份期间文件有变化，已停止。')
  for (const { key, before, after } of state.changes) {
    const dest = join(dir, key)
    const folder = dirname(dest)
    mkdirSync(folder, { recursive: true })
    if (realpathSync(folder) !== folder) throw new Error(`目标目录包含链接：${folder}`)
    const temp = mkdtempSync(join(folder, '.sync-'))
    try {
      const next = join(temp, 'file')
      copyFileSync(join(ROOT, 'skills', key), next)
      chmodSync(next, after.mode)
      if (inspect(next).hash !== after.hash || JSON.stringify(inspect(dest)) !== JSON.stringify(before)) {
        throw new Error(`同步期间文件有变化：${key}`)
      }
      renameSync(next, dest)
    } finally {
      rmSync(temp, { recursive: true, force: true })
    }
  }
  if (plan(dir).changes.length) throw new Error('同步后仍有差异，请核对备份清单。')
  console.log(`已核验 ${label} 的 ${state.installed} 个技能与源版本 ${state.version} 一致。`)
}

if (!client || client === 'codex') sync('codex', codex)
if (!client || client === 'dsh') sync('dsh', stat(join(dsh, 'gungnir')) ? join(dsh, 'gungnir') : dsh)
