# AI 1:1 수업 준비 자료 (공개)

AI 1:1 수업 수강생이 수업 전에 쓰는 공개 자료다. 지금은 한 번에 설치 스크립트가 있다.

- 안내 페이지: 이 저장소의 GitHub Pages 주소(`index.html`). Windows와 맥을 탭으로 나눴고, 맥에서 열면 맥 탭이 먼저 보인다.
- Windows: `v1/install-windows.ps1` (더블클릭용 `v1/install-windows.bat`)
- 맥(Apple Silicon, macOS 13 이상): `v1/install-mac.sh`

이 저장소는 공개다. 수강생 이름, 연락처, 서베이 응답, 수업 기록 같은 개인 자료는 넣지 않는다. 그런 자료는 비공개 저장소에서만 다룬다.

수강생에게 안내 페이지 링크를 처음 보낸 뒤부터는 `v1/`의 파일을 고치지 않는다(2026-12-23까지는 보낸 적이 없어 v1을 직접 고쳤다). 고칠 일이 생기면 `v2/`를 새로 만들고 `index.html`의 주소를 바꾼다. 이미 받은 링크의 내용이 몰래 바뀌지 않게 하려는 것이다.

`.gitattributes`가 Windows 스크립트는 바이트 그대로(CRLF), 맥 스크립트는 LF로 올라가게 한다. `install-windows.ps1`은 BOM이 있는 UTF-8로 저장한다. Windows 기본 PowerShell(5.1)이 BOM 없는 파일의 한글을 깨뜨려 읽기 때문이다.
