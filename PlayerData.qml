pragma Singleton

import QtQml
import Quickshell
import Quickshell.Services.Mpris
import "."

Singleton {
  id: root

  readonly property var player: Mpris.players.values.filter(v => v.dbusName === Settings.player)[0]
  readonly property bool isPlaying: (root.player?.playbackState === MprisPlaybackState.Playing) ?? false
  readonly property string lyricsCacheDir: `${Quickshell.env("XDG_CACHE_HOME")}/quickshell/lyrics`
  readonly property string artsCacheDir: `${Quickshell.env("XDG_CACHE_HOME")}/quickshell/art`

  property string lastTrack: ''
  property var lyrics: ({
      available: false,
      lyrics: []
    })
  property string localArt: ''
  property string currentLyric: lyrics.available ? (lyrics.lyrics.filter(line => line[0] <= player.position).pop()?.[1] ?? '') : ''
  readonly property int currentLyricIndex: lyrics.available ? lyrics.lyrics.reduce((acc, line, i) => line[0] <= player.position ? i : acc, -1) : -1

  Connections {
    target: root.player

    function onPostTrackChanged() {
      const id = `${root.player.trackTitle}:${root.player.trackArtist}`
      if (id === root.lastTrack)
        return
      root.lastTrack = id

      // lyric fetch and cache

      root.lyrics = {
        available: false,
        lyrics: []
      }

      const cachePath = `${root.lyricsCacheDir}/${Utils.hash(id)}.json`

      Utils.readFile(cachePath, text => {
        if (root.lastTrack !== id)
          return
        if (text) {
          root.lyrics = JSON.parse(text)
          return
        }

        const fetchLrclib = () => {
          const xhr = new XMLHttpRequest()
          xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || root.lastTrack !== id)
              return

            const data = xhr.status === 200 && JSON.parse(xhr.responseText)
            if (!data?.syncedLyrics)
              return

            const lyrics = data.syncedLyrics.split('\n').map(line => {
              const [, mm, ss, cs, words] = line.match(/\[(..):(..)\.(..)\] ?(.*)/)
              const time = (+mm) * 60 + (+ss) + (+cs) / 100
              return [time, words]
            })

            root.lyrics = { available: true, lyrics }
            Utils.writeFile(cachePath, JSON.stringify(root.lyrics))
          }
          xhr.open('GET', `https://lrclib.net/api/get?track_name=${encodeURIComponent(player.trackTitle)}&artist_name=${encodeURIComponent(player.trackArtist)}`)
          xhr.send()
        }

        const search = new XMLHttpRequest()
        search.onreadystatechange = () => {
          if (search.readyState !== XMLHttpRequest.DONE || root.lastTrack !== id)
            return

          const hit = search.status === 200 && JSON.parse(search.responseText).hits[0]
          if (!hit)
            return fetchLrclib()

          const song = new XMLHttpRequest()
          song.onreadystatechange = () => {
            if (song.readyState !== XMLHttpRequest.DONE || root.lastTrack !== id)
              return

            const lines = song.status === 200 && JSON.parse(song.responseText).lyrics?.lines
            if (!lines?.length)
              return fetchLrclib()

            root.lyrics = { available: true, lyrics: lines.map(line => [line.begin, line.text]) }
            Utils.writeFile(cachePath, JSON.stringify(root.lyrics))
          }
          song.open('GET', `https://lrc.red/s/${hit.isrc}.song.json`)
          song.send()
        }
        search.open('GET', `https://lrc.red/search.json?q=${encodeURIComponent(`${player.trackTitle} ${player.trackArtist}`)}`)
        search.send()
      })

      // art extraction and cache

      const metadata = root.player.metadata
      const local = metadata['mpris:trackid'].startsWith('/com/spotify/local/')

      root.localArt = ''

      if (local) {
        const artCachePath = `${root.artsCacheDir}/${Utils.hash(id)}.jpg`

        Utils.readFile(artCachePath, text => {
          if (root.lastTrack !== id)
            return
          if (text) {
            root.localArt = artCachePath
            return
          }

          Utils.exec(['xdg-user-dir', 'MUSIC'], musicDir => {
            if (root.lastTrack !== id)
              return

            Utils.exec(['sh', '-c', 'find "$1" -maxdepth 1 -type f -iname "$2.*" -print -quit', 'sh', musicDir.trim(), metadata['xesam:title']], file => {
              if (root.lastTrack !== id || !file.trim())
                return

              Utils.exec({
                command: ['sh', '-c', `mkdir -p "$(dirname '${artCachePath}')" && ffmpeg -y -i '${file.trim().replace(/'/g, "'\\''")}' -an -c:v copy -update 1 '${artCachePath}'`]
              }, () => {
                if (root.lastTrack !== id)
                  return
                root.localArt = artCachePath
              })
            })
          })
        })
      }
    }
  }
}
