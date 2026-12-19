# AI 1:1 수업 준비 자료 (공개)

AI 1:1 수업 수강생이 수업 전에 쓰는 공개 자료다. 지금은 Windows용 한 번에 설치 스크립트만 있다.

- 안내 페이지: 이 저장소의 GitHub Pages 주소(`index.html`)
- 스크립트: `v1/install-windows.ps1` (더블클릭용 `v1/install-windows.bat`)

이 저장소는 공개다. 수강생 이름, 연락처, 서베이 응답, 수업 기록 같은 개인 자료는 넣지 않는다. 그런 자료는 비공개 저장소에서만 다룬다.

`v1/`의 파일은 한 번 공개한 뒤에는 고치지 않는다. 고칠 일이 생기면 `v2/`를 새로 만들고 `index.html`의 주소를 바꾼다. 이미 받은 링크의 내용이 몰래 바뀌지 않게 하려는 것이다.

`install-windows.ps1`은 BOM이 있는 UTF-8로 저장한다. Windows 기본 PowerShell(5.1)이 BOM 없는 파일의 한글을 깨뜨려 읽기 때문이다.
