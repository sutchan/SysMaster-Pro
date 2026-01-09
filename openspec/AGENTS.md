OpenSpec 浣跨敤璇存槑
AI 缂栫▼鍔╂墜浣跨敤 OpenSpec 杩涜瑙勮寖椹卞姩寮€鍙戠殑鎸囧崡銆?
## 蹇€熸鏌ユ竻鍗?
- 鎼滅储鐜版湁宸ヤ綔锛歚openspec spec list --long`锛宍openspec list`锛堜粎浣跨敤 `rg` 杩涜鍏ㄦ枃鎼滅储锛?
- 纭畾鑼冨洿锛氭柊鍔熻兘 vs 淇敼鐜版湁鍔熻兘
- 閫夋嫨鍞竴鐨?`change-id`锛氱煭妯嚎鍒嗛殧鏍煎紡锛屽姩璇嶅紑澶达紙`add-`銆乣update-`銆乣remove-`銆乣refactor-`锛?
- 鍒涘缓妯℃澘锛歚proposal.md`銆乣tasks.md`銆乣design.md`锛堜粎鍦ㄩ渶瑕佹椂锛夛紝浠ュ強姣忎釜鍙楀奖鍝嶅姛鑳界殑澧為噺瑙勮寖
- 缂栧啓澧為噺锛氫娇鐢?`## ADDED|MODIFIED|REMOVED|RENAMED Requirements`锛涙瘡涓姹傝嚦灏戝寘鍚竴涓?`#### Scenario:`
- 楠岃瘉锛歚openspec validate [change-id] --strict` 骞朵慨澶嶉棶棰?
- 璇锋眰鎵瑰噯锛氬湪鎻愭鑾峰緱鎵瑰噯涔嬪墠锛屼笉瑕佸紑濮嬪疄鐜?
## 涓変釜闃舵宸ヤ綔娴?
### 闃舵 1锛氬垱寤哄彉鏇?
褰撴偍闇€瑕佷互涓嬫搷浣滄椂锛屽垱寤烘彁妗堬細
- 娣诲姞鍔熻兘鎴栬兘鍔?
- 杩涜鐮村潖鎬у彉鏇达紙API銆佹灦鏋勶級
- 淇敼鏋舵瀯鎴栨牱寮?
- 浼樺寲鎬ц兘锛堥噸鏋勯鏈熻涓猴級
- 鏇存柊瀹夊叏鏍峰紡
瑙﹀彂璇嶇ず渚嬶細
- "璇锋垜鍒涘缓涓€涓彉鏇存彁妗?
- "璇锋垜瑙勫垝涓€涓彉鏇?
- "璇锋垜鍒涘缓涓€涓彁妗?
- "鎴戞兂鍒涘缓涓€涓鑼冩彁妗?
- "鎴戞兂鍒涘缓涓€涓鑼?
娓呮櫚鍖归厤鎸囧崡锛?
- 鍖呭惈浠ヤ笅涔嬩竴锛歚proposal`銆乣change`銆乣spec`
- 缁撳悎浠ヤ笅涔嬩竴锛歚create`銆乣plan`銆乣make`銆乣start`銆乣help`
璺宠繃鎻愭鐨勬儏鍐碉細
- 閿欒淇锛堟仮澶嶉鏈熻涓猴級
- 缂栧啓閿欒銆佹牸寮忋€佹敞閲婁慨鏀?
- 渚濊禆鏇存柊锛堥潪鐮村潖鎬э級
- 閰嶇疆淇敼
- 鐜版湁琛屼负鐨勬祴璇?
**宸ヤ綔娴?*
1. 鏌ョ湅 `openspec/project.md`銆乣openspec list` 鍜?`openspec list --specs` 浠ヤ簡瑙ｅ綋鍓嶄笂涓嬫枃浠躲€?
2. 閫夋嫨鍞竴鐨勫姩璇嶅紑澶?`change-id`锛屽苟鍦?`openspec/changes/<id>/` 涓嬪垱寤?`proposal.md`銆乣tasks.md`銆佸彲閫夌殑 `design.md` 鍜岃鑼冨閲忋€?
3. 浣跨敤 `## ADDED|MODIFIED|REMOVED|RENAMED Requirements` 鏋勫缓瑙勮寖澧為噺锛屾瘡涓姹傝嚦灏戝寘鍚竴涓?`#### Scenario:`銆?
4. 鎵ц `openspec validate <id> --strict` 骞跺湪鍒嗕韩鎻愭鍓嶈В鍐虫墍鏈夐棶棰樸€?
### 闃舵 2锛氬疄鐜板彉鏇?
灏嗚繖浜涙楠や綔涓?TODO 璺熻釜骞朵緷娆″畬鎴愩€?
1. **闃呰 proposal.md** - 浜嗚В瑕佹瀯寤虹殑鍐呭
2. **闃呰 design.md**锛堝鏋滃瓨鍦級- 浜嗚В鎶€鏈В鍐虫柟妗?
3. **闃呰 tasks.md** - 鑾峰彇瀹炵幇娓呭崟
4. **鎸夐『搴忓疄鐜颁换鍔?* - 鎸夐『搴忓畬鎴?
5. **纭瀹屾垚** - 鍦ㄦ洿鏂扮姸鎬佷箣鍓嶏紝纭繚 `tasks.md` 涓殑姣忎竴椤归兘宸插畬鎴?
6. **鏇存柊娓呭崟** - 瀹屾垚鎵€鏈夊伐浣滃悗锛屽皢姣忛」浠诲姟璁剧疆涓?`[x]`锛屼互娓呮櫚鍙嶆槧瀹為檯鎯呭喌
7. **绛夊緟鎵瑰噯** - 鍦ㄦ彁妗堢粡杩囧鏍稿拰鎵瑰噯涔嬪墠锛屼笉瑕佸紑濮嬪疄鐜?
### 闃舵 3锛氬畬鎴愬彉鏇?
鎻愪氦鍚庯紝鍒涘缓鐙壒鐨?PR 鏉ワ細
- 灏?`changes/[name]/` 绉诲姩鍒?`changes/archive/YYYY-MM-DD-[name]/`
- 濡傛灉鍔熻兘鍙戠敓鍙樺寲锛屾洿鏂?`specs/`
- 瀵逛簬浠呭伐浣滃彉鏇达紝浣跨敤 `openspec archive <change-id> --skip-specs --yes`锛堝缁堟槑纭紶閫掑彉鏇?ID锛?
- 鎵ц `openspec validate --strict` 浠ョ‘淇濆畬鎴愮殑鍙樻洿閫氳繃楠岃瘉
## 鎵ц浠讳綍浠诲姟涔嬪墠
**涓婁笅鏂囦欢妫€鏌ユ竻鍗曪細**
- [ ] 闃呰 `specs/[capability]/spec.md` 涓殑鐩稿叧瑙勮寖
- [ ] 妫€鏌?`changes/` 涓殑寰呭鐞嗗彉鏇存槸鍚﹀瓨鍦ㄥ啿绐?
- [ ] 闃呰 `openspec/project.md` 浠ヤ簡瑙ｈ寖鍥?
- [ ] 鎵ц `openspec list` 鏌ョ湅娲昏穬鍙樻洿
- [ ] 鎵ц `openspec list --specs` 鏌ョ湅鐜版湁鍔熻兘
**鍒涘缓瑙勮寖涔嬪墠锛?*
- 濮嬬粓妫€鏌ュ姛鑳芥槸鍚﹀凡瀛樺湪
- 浼樺厛淇敼鐜版湁瑙勮寖锛岃€屼笉鏄垱寤洪噸澶嶉」
- 浣跨敤 `openspec show [spec]` 鏌ョ湅褰撳墠鐘舵€?
- 濡傛灉璇锋眰涓嶆槑纭紝鍦ㄥ垱寤烘涔嬪墠鎻愬嚭 1-2 涓槑纭棶棰?
### 鎼滅储鎸囧崡
- 鏌ユ壘瑙勮寖锛歚openspec spec list --long`锛堟垨鐢ㄤ簬鑴氭湰鐨?`--json`锛?
- 鏌ユ壘鍙樻洿锛歚openspec list`锛堟垨宸插純鐢ㄤ絾浠嶅彲鐢ㄧ殑 `openspec change list --json`锛?
- 鏄剧ず璇︽儏锛?
  - 瑙勮寖锛歚openspec show <spec-id> --type spec`锛堜娇鐢?`--json` 杩涜澶勭悊锛?
  - 鍙樻洿锛歚openspec show <change-id> --json --deltas-only`
- 鍏ㄦ枃鎼滅储锛堜娇鐢?ripgrep锛夛細`rg -n "Requirement:|Scenario:" openspec/specs`
## 蹇€熷紑濮?
### CLI 鍛戒护
```bash
# 鍩烘湰鍛戒护
openspec list                  # 鍒楀嚭娲昏穬鍙樻洿
openspec list --specs          # 鍒楀嚭瑙勮寖
openspec show [item]           # 鏄剧ず鍙樻洿鎴栬鑼?
openspec validate [item]       # 楠岃瘉鍙樻洿鎴栬鑼?
openspec archive <change-id> [--yes|-y]   # 鎻愪氦鍚庡綊妗ｏ紙娣诲姞 --yes 鐢ㄤ簬闈炰氦浜掑紡鎵ц锛?
# 椤圭洰绠＄悊
openspec init [path]           # 鍒濆鍖?OpenSpec
openspec update [path]         # 鏇存柊璇存槑鏂囦欢
# 浜や簰妯″紡
openspec show                  # 鎻愮ず閫夋嫨
openspec validate              # 鎵归噺楠岃瘉妯″紡
# 璋冭瘯
openspec show [change] --json --deltas-only
openspec validate [change] --strict
```
### 鍛戒护鏍囪
- `--json` - 鏈哄櫒鍙杈撳嚭
- `--type change|spec` - 娑堥櫎椤圭洰姝т箟
- `--strict` - 鍏ㄩ潰楠岃瘉
- `--no-interactive` - 绂佺敤鎻愮ず
- `--skip-specs` - 褰掓。鏃朵笉鏇存柊瑙勮寖
- `--yes`/`-y` - 璺宠繃纭鎻愮ず锛堥潪浜や簰寮忓綊妗ｏ級
## 鐩綍缁撴瀯
```
openspec/
鈹溾攢鈹€ project.md              # 椤圭洰瀹氫箟
鈹溾攢鈹€ specs/                  # 褰撳墠浜嬪疄 - 宸叉瀯寤虹殑鍐呭
鈹?  鈹斺攢鈹€ [capability]/       # 鍗曚釜鑱氱劍鍔熻兘
鈹?      鈹溾攢鈹€ spec.md         # 瑕佹眰鍜屼笂涓嬫枃
鈹?      鈹斺攢鈹€ design.md       # 鎶€鏈璁?
鈹溾攢鈹€ changes/                # 鎻愭 - 搴旀瀯寤虹殑鍐呭
鈹?  鈹溾攢鈹€ [change-name]/
鈹?  鈹?  鈹溾攢鈹€ proposal.md     # 鍘熷洜銆佸唴瀹广€佸奖鍝?
鈹?  鈹?  鈹溾攢鈹€ tasks.md        # 瀹炵幇娓呭崟
鈹?  鈹?  鈹溾攢鈹€ design.md       # 鎶€鏈В鍐虫柟妗堬紙鍙€夛紱鍙傝€冭鑼冿級
鈹?  鈹?  鈹斺攢鈹€ specs/          # 澧為噺鍙樻洿
鈹?  鈹?      鈹斺攢鈹€ [capability]/
鈹?  鈹?          鈹斺攢鈹€ spec.md # ADDED/MODIFIED/REMOVED
鈹?  鈹斺攢鈹€ archive/            # 宸插畬鎴愬彉鏇?
```
## 鍒涘缓鍙樻洿鎻愭
### 鍐崇瓥鏍?
```
鏂拌姹傦紵
鈹溾攢鈹€ 淇缁存姢瑙勮寖琛屼负鐨勯敊璇紵  鈫?鐩存帴淇
鈹溾攢鈹€ 缂栧啓閿欒/鏍煎紡/娉ㄩ噴锛? 鈫?鐩存帴淇  
鈹溾攢鈹€ 鏂板姛鑳?鑳藉姏锛? 鈫?鍒涘缓鎻愭
鈹溾攢鈹€ 鐮村潖鎬у彉鏇达紵  鈫?鍒涘缓鎻愭
鈹溾攢鈹€ 鏋舵瀯鍙樻洿锛? 鈫?鍒涘缓鎻愭
鈹斺攢鈹€ 涓嶆槑纭紵  鈫?鍒涘缓鎻愭锛堟洿瀹夊叏锛?
```
### 鎻愭缁撴瀯
1. **鍒涘缓鐩綍锛?* `changes/[change-id]/`锛堢煭妯嚎鍒嗛殧鏍煎紡锛屽姩璇嶅紑澶达紝鍞竴锛?
2. **缂栧啓 proposal.md锛?*
```markdown
# 鍙樻洿锛?鍙樻洿鐨勭畝瑕佹弿杩?
## 鍘熷洜
[1-2 鍙ヨ瘽鎻忚堪闂/鏈轰細]
## 鍙樻洿鍐呭
- [鍙樻洿瑕佺偣鍒楄〃]
- [鐮村潖鎬у彉鏇存爣璁颁负 **BREAKING**]
## 褰卞搷
- 鍙楀奖鍝嶇殑瑙勮寖锛?鍒楀嚭鍔熻兘>
- 鍙楀奖鍝嶇殑浠ｇ爜锛?鍏抽敭鏂囦欢/绯荤粺>
```
3. **鍒涘缓瑙勮寖澧為噺锛?* `specs/[capability]/spec.md`
```markdown
## ADDED Requirements
### Requirement: 鏂板姛鑳?
绯荤粺蹇呴』鎻愪緵...
#### Scenario: 鎴愬姛妗堜緥
- **WHEN** 鐢ㄦ埛鎵ц鎿嶄綔
- **THEN** 棰勬湡缁撴灉
## MODIFIED Requirements
### Requirement: 鐜版湁鍔熻兘
[瀹屾暣淇敼鍚庣殑瑕佹眰]
## REMOVED Requirements
### Requirement: 鏃у姛鑳?
**鍘熷洜锛?*<涓轰粈涔堝垹闄?
**杩佺Щ锛?*<濡備綍澶勭悊>
```
濡傛灉澶氫釜鍔熻兘鍙楀埌褰卞搷锛岃鍦?`changes/[change-id]/specs/<capability>/spec.md` 涓嬪垱寤哄涓閲忔枃浠?- 姣忎釜鍔熻兘涓€涓€?
4. **鍒涘缓 tasks.md锛?*
```markdown
## 1. 瀹炵幇
- [ ] 1.1 鍒涘缓鏁版嵁搴撴灦鏋?
- [ ] 1.2 瀹炵幇 API 绔偣
- [ ] 1.3 娣诲姞鍓嶇缁勪欢
- [ ] 1.4 缂栧啓娴嬭瘯
```
5. **鍦ㄩ渶瑕佹椂鍒涘缓 design.md锛?*
濡傛灉婊¤冻浠ヤ笅浠讳綍鏉′欢锛屽垯鍒涘缓 `design.md`锛涘惁鍒欑渷鐣ワ細
- 璺ㄥ煙鍙樻洿锛堝涓湇鍔?妯″潡锛夋垨鏂版灦鏋勬牱寮?
- 鏂扮殑澶栭儴渚濊禆鎴栭噸澶ф暟鎹被鍨嬪彉鏇?
- 瀹夊叏鎬с€佹€ц兘鎴栨墿灞曟€?
- 浠庢妧鏈В鍐虫柟妗堜腑鍙楃泭鐨勬牱寮?
鏈€灏忓寲 `design.md` 妯℃澘锛?
```markdown
## 涓婁笅鏂囦欢
[鑳屾櫙銆佸姩鏈恒€佸埄鐩婄浉鍏砞
## 鐩爣 / 闈炵洰鏍?
- 鐩爣锛歔...]
- 闈炵洰鏍囷細[...]
## 鍐崇瓥
- 鍐崇瓥锛歔鍐呭鍜岀悊鐢盷
- 鑰冭檻鐨勬浛浠ｆ柟妗堬細[閫夐」 + 鐞嗙敱]
## 椋庨櫓 / 褰卞搷
- [椋庨櫓] 鈫?缂撹В鎺柦
## 杩佺Щ璁″垝
[姝ラ銆佸洖婊歖
## 鏈В鍐抽棶棰?
- [...]
```
## 瑙勮寖鏂囦欢鏍煎紡
### 鍏抽敭锛氬満鏅牱寮?
**姝ｇ‘**锛堜娇鐢?`#### 鏍囬`锛夛細
```markdown
#### Scenario: 鐢ㄦ埛鐧诲綍鎴愬姛
- **WHEN** 鎻愪緵鏈夋晥鍑瘉
- **THEN** 杩斿洖 JWT 浠ょ墝
```
**閿欒**锛堜笉瑕佷娇鐢ㄩ」鐩鍙锋垨鏂滀綋锛夛細
```markdown
- **Scenario: 鐢ㄦ埛鐧诲綍**  鉁?
**Scenario**: 鐢ㄦ埛鐧诲綍     鉁?
### Scenario: 鐢ㄦ埛鐧诲綍      鉁?
```
姣忎釜瑕佹眰蹇呴』鑷冲皯鏈変竴涓満鏅€?
### 瑕佹眰鏍煎紡
- 浣跨敤 SHALL/MUST 琛ㄧず瑙勮寖鎬ц姹傦紙閬垮厤浣跨敤 should/may锛岄櫎闈炴湁鎰忛潪瑙勮寖鎬э級
### 澧為噺鎿嶄綔
- `## ADDED Requirements` - 鏂板姛鑳?
- `## MODIFIED Requirements` - 淇敼鐨勮涓?
- `## REMOVED Requirements` - 宸插純鐢ㄧ殑鍔熻兘
- `## RENAMED Requirements` - 鍚嶇О鍙樻洿
鏍囬鍖归厤浣跨敤 `trim(header)` - 閬垮厤绌烘牸銆?
#### 浣曟椂浣跨敤 ADDED 涓?MODIFIED
- ADDED锛氬紩鍏ュ彲浠ヤ綔涓虹嫭绔嬭姹傜殑鏂板姛鑳芥垨瀛愬姛鑳姐€傚綋鍙樻洿棣栨鍑虹幇鏃讹紙渚嬪锛屾坊鍔?"鏂扮殑鍛戒护閰嶇疆"锛夛紝浼樺厛浣跨敤 ADDED锛岃€屼笉鏄慨鏀圭幇鏈夎姹傜殑瀹氫箟銆?
- MODIFIED锛氫慨鏀圭幇鏈夎姹傜殑琛屼负銆佸亣璁炬垨楠屾敹鏍囧噯銆傚缁堝畬鍏ㄦ洿鏂拌姹傚唴瀹癸紙鏍囬 + 鎵€鏈夊満鏅級銆傚綊妗ｅ櫒灏嗙敤鎮ㄦ彁渚涚殑鍐呭鏇挎崲鏁翠釜瑕佹眰锛涢儴鍒嗗閲忎細涓㈠け涔嬪墠鐨勮缁嗕俊鎭€?
- RENAMED锛氫粎褰撳悕绉颁慨鏀规椂浣跨敤銆傚鏋滄偍杩樹慨鏀逛簡琛屼负锛岃浣跨敤 RENAMED锛堝悕绉帮級鍜?MODIFIED锛堝唴瀹癸級寮曞叆鏂板悕绉般€?
甯歌闄烽槺锛氫娇鐢?MODIFIED 娣诲姞鏂伴噸鐐硅€屼笉鍖呭惈涔嬪墠鐨勫畬鏁存洿鏂拌姹傚唴瀹癸紙鏍囬 + 鎵€鏈夊満鏅級銆傝繖浼氬鑷村綊妗ｆ椂涓㈠け缁嗚妭銆傚鏋滄偍娌℃湁鏄庣‘淇敼鐜版湁瑕佹眰锛岃鍦?ADDED 涓嬫坊鍔犳柊瑕佹眰銆?
姝ｇ‘缂栧啓 MODIFIED 瑕佹眰锛?
1) 鍦?`openspec/specs/<capability>/spec.md` 涓壘鍒扮幇鏈夎姹傘€?
2) 澶嶅埗鏁翠釜瑕佹眰鍧楋紙浠?`### Requirement: ...` 鍒板叾涓婁笅鏂囷級銆?
3) 灏嗗叾绮樿创鍒?`## MODIFIED Requirements` 涓嬶紝骞剁紪杈戜互鍙嶆槧鏂拌涓恒€?
4) 纭繚鏍囬鏂囨湰瀹屽叏鍖归厤锛堜慨鍓┖鏍硷級锛屽苟淇濇寔鑷冲皯涓€涓?`#### Scenario:`銆?
RENAMED 绀轰緥锛?
```markdown
## RENAMED Requirements
- FROM: `### Requirement: Login`
- TO: `### Requirement: User Authentication`
```
## 閿欒鎺掗櫎
### 甯歌閿欒
**"Change must have at least one delta"**
- 妫€鏌?`changes/[name]/specs/` 瀛樺湪 .md 鏂囦欢
- 楠岃瘉鏂囦欢鏈夋搷浣滃墠缂€锛歚# ADDED Requirements`
**"Requirement must have at least one scenario"**
- 妫€鏌ュ満鏅娇鐢?`#### Scenario:` 鏍煎紡锛? 涓┖鏍?
- 涓嶈浣跨敤椤圭洰绗﹀彿鎴栨枩浣撲綔涓哄満鏅爣棰?
**鎰忓涓婁笅鏂囪В鏋愰敊璇?*
- 鏄庣‘鏍煎紡瑕佹眰锛歚#### Scenario: Name`
- 璋冭瘯锛歚openspec show [change] --json --deltas-only`
### 楠岃瘉鎻愮ず
```bash
# 濮嬬粓浣跨敤涓ユ牸妯″紡杩涜鍏ㄩ潰楠岃瘉
openspec validate [change] --strict
# 娴嬭瘯澧為噺瑙ｆ瀽
openspec show [change] --json | jq '.deltas'
# 妫€鏌ョ壒瀹氳姹?
openspec show [spec] --json -r 1
```
## 蹇€熻矾寰勮剼鏈?
```bash
# 1) 鎺㈢储褰撳墠鐘舵€?
openspec spec list --long
openspec list
# 鍙€夊叏鏂囨悳绱細
# rg -n "Requirement:|Scenario:" openspec/specs
# rg -n "^#|Requirement:" openspec/changes
# 2) 閫夋嫨鍙樻洿 ID 骞跺垱寤烘
CHANGE=add-two-factor-auth
mkdir -p openspec/changes/$CHANGE/{specs/auth}
printf "## 鍘熷洜\n...\n\n## 鍙樻洿鍐呭\n- ...\n\n## 褰卞搷\n- ...\n" > openspec/changes/$CHANGE/proposal.md
printf "## 1. 瀹炵幇\n- [ ] 1.1 ...\n" > openspec/changes/$CHANGE/tasks.md
# 3) 娣诲姞澧為噺锛堢ず渚嬶級
cats > openspec/changes/$CHANGE/specs/auth/spec.md << 'EOF'
## ADDED Requirements
### Requirement: 鍙屽洜绱犻獙璇?
鐢ㄦ埛蹇呴』鍦ㄦ敞鍐岃繃绋嬩腑鎻愪緵绗簩涓洜绱犮€?
#### Scenario: 闇€瑕?OTP
- **WHEN** 鎻愪緵鏈夋晥鍑瘉
- **THEN** 闇€瑕?OTP 楠岃瘉
EOF
# 4) 楠岃瘉
openspec validate $CHANGE --strict
```
## 澶氬姛鑳界ず渚?
```
openspec/changes/add-2fa-notify/
鈹溾攢鈹€ proposal.md
鈹溾攢鈹€ tasks.md
鈹斺攢鈹€ specs/
    鈹溾攢鈹€ auth/
    鈹?  鈹斺攢鈹€ spec.md   # ADDED: 鍙屽洜绱犻獙璇?
    鈹斺攢鈹€ notifications/
        鈹斺攢鈹€ spec.md   # ADDED: OTP 閭欢閫氱煡
```
auth/spec.md
```markdown
## ADDED Requirements
### Requirement: 鍙屽洜绱犻獙璇?
...
```
notifications/spec.md
```markdown
## ADDED Requirements
### Requirement: OTP 閭欢閫氱煡
...
```
## 鏈€浣冲疄璺?
### 浼樺厛绠€鍖?
- 榛樿灏戜簬 100 琛屾柊浠ｇ爜
- 鍗曟枃浠跺疄鐜帮紝鐩村埌璇佹槑涓嶈冻
- 鏃犳槑纭悊鐢遍伩鍏嶄娇鐢ㄦ
- 閫夋嫨鍙潬銆佹垚鍔熺殑鏍峰紡
### 澶嶆潅鎬цЕ鍙戝洜绱?
浠呭湪浠ヤ笅鎯呭喌涓嬫坊鍔犲鏉傛€э細
- 鎬ц兘鏁版嵁鏄剧ず褰撳墠瑙ｅ喅鏂规澶樊
- 鍏蜂綋瑙勮寖瑕佹眰锛?1000 鐢ㄦ埛锛?100MB 鏁版嵁锛?
- 澶氫釜闇€瑕佸崗璋冪殑瀹屾垚鐢ㄤ緥
### 浼橀泤寮曠敤
- 浣跨敤 `file.ts:42` 鏍煎紡琛ㄧず浠ｇ爜浣嶇疆
- 灏嗚鑼冨紩鐢ㄤ负 `specs/auth/spec.md`
- 閾炬帴鐩稿叧鍙樻洿鍜?PR
### 鍔熻兘鍛藉悕
- 浣跨敤鍔ㄨ瘝-鍚嶈瘝锛歚user-auth`銆乣payment-capture`
- 姣忎釜鍔熻兘鍗曚竴鐢ㄩ€?
- 10 鍒嗛挓鍙悊瑙ｈ鑼?
- 濡傛灉鎻忚堪闇€瑕?AND"锛屽垯鎷嗗垎
### 鍙樻洿 ID 鍛藉悕
- 浣跨敤鐭í绾垮垎闅旀牸寮忥紝绠€鐭笖鎻忚堪鎬э細`add-two-factor-auth`
- 浼樺厛浣跨敤鍔ㄨ瘝寮€澶村墠缂€锛歚add-`銆乣update-`銆乣remove-`銆乣refactor-`
- 纭繚鍞竴鎬э紱濡傛灉宸茶浣跨敤锛屾坊鍔?`-2`銆乣-3` 绛?
## 宸ュ叿閫夋嫨鎸囧崡
| 浠诲姟 | 宸ュ叿 | 鍘熷洜 |
|------|------|-----|
| 鎸夋牱寮忔悳绱㈡枃浠?| Glob | 蹇€熸牱寮忓尮閰?|
| 鎼滅储浠ｇ爜鍐呭 | Grep | 浼樺寲鐨勬鍒欐悳绱?|
| 璇诲彇鐗瑰畾鏂囦欢 | Read | 鐩存帴鏂囦欢璁块棶 |
| 鎺㈢储鏈煡鑼冨洿 | Task | 澶氭楠ゅ崗璋?|
## 閿欒鎭㈠
### 鍙樻洿鍐茬獊
1. 鎵ц `openspec list` 鏌ョ湅娲昏穬鍙樻洿
2. 妫€鏌ラ噸澶嶈鑼?
3. 涓庡彉鏇存墍鏈夎€呭崗璋?
4. 鑰冭檻鍚堝苟鎻愭
### 楠岃瘉澶辫触
1. 浣跨敤 `--strict` 鏍囪鎵ц
2. 妫€鏌?JSON 杈撳嚭浠ヨ幏鍙栧畬鏁翠俊鎭?
3. 楠岃瘉瑙勮寖鏂囦欢鏍煎紡
4. 纭繚涓婁笅鏂囨牸寮忔纭?
### 缂哄皯涓婁笅鏂囦欢
1. 鍏堥槄璇?project.md
2. 妫€鏌ョ浉鍏宠鑼?
3. 鏌ョ湅鏈€杩戠殑瀹屾垚
4. 璇锋眰婢勬竻
## 蹇€熷弬鑰?
### 鍖哄煙鎸囩ず鍣?
- `changes/` - 宸叉彁璁紝灏氭湭鏋勫缓
- `specs/` - 宸叉瀯寤哄拰鎻愪氦
- `archive/` - 宸插畬鎴愬彉鏇?
### 鏂囦欢鐢ㄩ€?
- `proposal.md` - 鍘熷洜鍜屽唴瀹?
- `tasks.md` - 瀹炵幇姝ラ
- `design.md` - 鎶€鏈В鍐虫柟妗?
- `spec.md` - 瑕佹眰鍜岃涓?
### CLI 瑕佺偣
```bash
openspec list              # 杩涘寲濡備綍锛?
openspec show [item]       # 鏌ョ湅璇︽儏
openspec validate --strict # 鏄惁姝ｇ‘锛?
openspec archive <change-id> [--yes|-y]  # 鏍囪瀹屾垚锛堟坊鍔?--yes 鐢ㄤ簬鑷姩鍖栵級
```
璁颁綇锛氳鑼冩槸浜嬪疄銆傚彉鏇存槸鎻愭銆備繚鎸佸畠浠悓姝ャ€?
## 椤圭洰鐗瑰畾瑙勮寖
### 浠ｇ爜瑙勮寖
- **Dart 浠ｇ爜瑙勮寖**锛?
  - 缂╄繘浣跨敤 2 涓┖鏍?
  - 姣忚涓嶈秴杩?80 涓瓧绗?
  - 鏂规硶鍙傛暟瓒呰繃 3 涓椂锛屾瘡琛屼竴涓弬鏁?
  - 绫诲悕浣跨敤澶ч┘宄板懡鍚嶆硶锛圲pperCamelCase锛?
  - 鏂规硶鍚嶃€佸嚱鏁板悕浣跨敤灏忛┘宄板懡鍚嶆硶锛坙owerCamelCase锛?
  - 绉佹湁鏂规硶/鍙橀噺浠ヤ笅鍒掔嚎寮€澶?
  - 甯冨皵鍙橀噺浠s/has寮€澶?
  - 甯搁噺浣跨敤鍏ㄥぇ鍐欏姞涓嬪垝绾?
- **Flutter 浠ｇ爜瑙勮寖**锛?
  - 鏃犵姸鎬佺粍浠朵娇鐢?`StatelessWidget` 鍚庣紑
  - 鏈夌姸鎬佺粍浠朵娇鐢?`StatefulWidget` 鍚庣紑
  - 缁勪欢鐘舵€佺被浣跨敤涓嬪垝绾垮紑澶达紝涓庣粍浠剁被鍚嶅搴?
  - 浼樺厛浣跨敤 `Column` 鍜?`Row` 杩涜甯冨眬
  - 閬垮厤宓屽杩囨繁锛堝缓璁笉瓒呰繃 5 灞傦級
### 椤圭洰缁撴瀯
```
lib/
鈹溾攢鈹€ config/            # 閰嶇疆鏂囦欢
鈹溾攢鈹€ main.dart          # 搴旂敤鍏ュ彛
鈹溾攢鈹€ models/            # 鏁版嵁妯″瀷
鈹溾攢鈹€ modules/           # 鍔熻兘妯″潡
鈹溾攢鈹€ pages/             # 椤甸潰缁勪欢
鈹溾攢鈹€ providers/         # 鐘舵€佺鐞?
鈹溾攢鈹€ screens/           # UI 灞忓箷
鈹溾攢鈹€ services/          # 鏈嶅姟灞?
鈹溾攢鈹€ utils/             # 宸ュ叿绫?
鈹斺攢鈹€ widgets/           # UI 缁勪欢
```
### 鐘舵€佺鐞?
- 绠€鍗曠姸鎬佷娇鐢?`setState`
- 涓瀷鐘舵€佷娇鐢?`Provider`
- 澶嶆潅鐘舵€佷娇鐢?`Riverpod`
### 娴嬭瘯瑙勮寖
- 娴嬭瘯绫诲瀷锛氬崟鍏冩祴璇曘€侀泦鎴愭祴璇曘€乄idget 娴嬭瘯
- 娴嬭瘯鏂囦欢鍛藉悕锛?
  - 鍗曞厓娴嬭瘯鏂囦欢锛歚妯″潡鍚峗test.dart`
  - 闆嗘垚娴嬭瘯鏂囦欢锛歚妯″潡鍚峗integration_test.dart`
  - Widget 娴嬭瘯鏂囦欢锛歚缁勪欢鍚峗widget_test.dart`
- 鏍稿績妯″潡娴嬭瘯瑕嗙洊鐜?> 80%
### Git 宸ヤ綔娴?
- 涓诲垎鏀細main锛堢ǔ瀹氱増锛夛紝寮€鍙戝垎鏀細develop
- 鍔熻兘鍒嗘敮锛歠eature/鍔熻兘鍚嶇О
- Bug 淇鍒嗘敮锛歜ugfix/闂鎻忚堪
- 鎻愪氦淇℃伅鏍煎紡锛歚[绫诲瀷] 绠€鐭弿杩癭
- 绫诲瀷鍖呮嫭锛歠eat锛堟柊鍔熻兘锛夈€乫ix锛堜慨澶嶏級銆乨ocs锛堟枃浠讹級銆乻tyle锛堟牱寮忥級銆乺efactor锛堥噸鏋勶級銆乼est锛堟祴璇曪級銆乧hore锛堟瀯寤鸿繃绋嬫垨杈呭姪宸ュ叿鍙樺姩锛?
### 鏂囦欢瑙勮寖
- 鎵€鏈夋ā鍧楀繀椤绘湁瀵瑰簲鐨勬枃浠舵枃浠讹紙浣嶄簬 docs/ 鐩綍涓嬶級
- 鏂囦欢蹇呴』鍖呭惈锛氬浣曘€佸姛鑳界壒鐐广€丄PI 璇存槑銆佷娇鐢ㄧず渚?
- 鏂囦欢浣跨敤 Markdown 鏍煎紡缂栧啓
- 浠ｇ爜淇敼鍚庡繀椤诲悓鏃舵洿鏂版枃浠?
- 鏂囦欢蹇呴』鍖呭惈鐗堟湰淇℃伅鍜屾洿鏂版棩鏈?
- 閲嶈鍙樻洿蹇呴』璁板綍鍦?CHANGELOG.md 涓
