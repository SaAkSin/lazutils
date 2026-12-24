# LazUtils
> 아띠 스튜디오 패키지로 만든 Lazarus의 LazUtils

UTF-8 문자열, 문자 집합 변환, 파일, XML, 로그, 트리와 해시를 다루는 유닛 모음입니다. FPSpreadsheet나 TAChart 같은 Lazarus의 컴포넌트를 쓸 때 바탕이 됩니다. 화면이 없는 프로그램과 리눅스 서버에서도 쓸 수 있습니다.

소스는 [Lazarus](https://www.lazarus-ide.org) 4.8의 `components/lazutils`에서 가져왔습니다. 고친 곳은 [Lazarus와 다른 점](#lazarus와-다른-점)에 적었습니다. Lazarus 프로젝트가 만든 공식 패키지는 아닙니다.

## 설치

아띠 스튜디오에서 프로젝트를 열고 **Project > Add Package...**에 `saaksin/lazutils`를 적습니다. 터미널에서는 이렇게 합니다.

```sh
arti add saaksin/lazutils
```

## 사용 예

```pascal
uses
  LazUTF8, LazFileUtils, LConvEncoding;

WriteLn(UTF8Length('한글A'));             // 3
WriteLn(UTF8Copy('아띠 스튜디오', 1, 2)); // 아띠
WriteLn(CP949ToUTF8(OldText));            // 완성형 한글을 UTF-8로
```

| 유닛 | 하는 일 |
| --- | --- |
| `LazUTF8`, `LazUTF16` | 글자 단위로 다루는 문자열 |
| `LConvEncoding` | CP949를 비롯한 문자 집합 변환 |
| `LazFileUtils`, `FileUtil` | 파일과 폴더, 경로 |
| `Laz2_DOM`, `Laz2_XMLRead`, `Laz2_XMLWrite` | UTF-8 XML |
| `LazLogger` | 로그 |
| `AvgLvlTree`, `LazFglHash`, `Maps` | 트리, 해시, 맵 |
| `Masks` | `*.pas` 같은 파일 이름 무늬 |
| `UTF8Process` | 다른 프로그램 실행 |
| `GraphType`, `GraphMath` | 이미지 형식과 도형 계산 |

## Lazarus와 다른 점

원본에서 네 유닛을 뺐습니다.

- `ObjectLists`, `FileReferenceList`: 링크 예외가 없는 GPL이라서 뺐습니다. 다른 유닛은 이 둘을 쓰지 않습니다.
- `LazUtils`, `fpmake`: Lazarus의 패키지를 빌드할 때만 씁니다.

번역 파일(`languages`)도 넣지 않았습니다.

세 유닛(`AvgLvlTree`, `LazFileUtils`, `LazUTF8`)에 `{$COPERATORS ON}`을 한 줄씩 넣었습니다. `+=` 같은 연산자를 쓰는데, 아띠 스튜디오는 이것을 켜는 `-Sc` 옵션 없이 컴파일하기 때문입니다. 동작은 원본과 같습니다.

## 버전

버전의 앞 두 자리는 Lazarus의 버전과 같습니다. `4.8.0`에는 Lazarus 4.8의 소스가 들어 있습니다. 이 패키지에서만 고친 것이 있으면 마지막 자리를 올립니다.

Lazarus의 새 버전을 가져올 때는 이렇게 합니다.

```sh
scripts/update.sh 4.8
git diff
tests/run.sh
```

## 시험

Free Pascal 3.2.4가 필요합니다. 모든 유닛을 아띠 스튜디오와 같은 옵션으로 컴파일하고, 한글이 든 문자열, 파일, XML을 시험합니다.

```sh
tests/run.sh
```

## 라이선스

원본과 같은 수정된 LGPL 2입니다. 링크 예외가 있어, 이 유닛을 쓰는 프로그램의 라이선스는 자유롭게 정할 수 있고 소스를 공개하지 않아도 됩니다. 이 유닛을 고쳐서 배포하면 고친 소스를 공개해야 합니다.

| 파일 | 내용 |
| --- | --- |
| [COPYING.modifiedLGPL.txt](COPYING.modifiedLGPL.txt) | 링크 예외 |
| [COPYING.LGPL.txt](COPYING.LGPL.txt) | LGPL 전문 |
| [COPYING.FPC](COPYING.FPC) | Free Pascal에서 온 유닛(XML 등)의 링크 예외 |

저작권은 각 유닛의 머리말에 적힌 사람들에게 있습니다. 이 저장소에서 더한 스크립트와 시험도 같은 라이선스입니다.
