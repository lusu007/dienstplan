# Changelog

## [0.21.2](https://github.com/lusu007/dienstplan/compare/v0.21.1...v0.21.2) (2026-12-05)


### Bug Fixes

* **ios:** persist project migrations and update IPA export ([#524](https://github.com/lusu007/dienstplan/issues/524)) ([430ce70](https://github.com/lusu007/dienstplan/commit/430ce706d6a0d65c75f7bf07f513880c55ac6dda))
* **ios:** remove unused flavor setup ([#526](https://github.com/lusu007/dienstplan/issues/526)) ([b65ad6d](https://github.com/lusu007/dienstplan/commit/b65ad6d0bda4c531154bffe542e8e8245e1d4a0a))

## [0.21.1](https://github.com/lusu007/dienstplan/compare/v0.21.0...v0.21.1) (2026-12-03)


### Bug Fixes

* **android:** optimize release builds and release share image resources ([#495](https://github.com/lusu007/dienstplan/issues/495)) ([d64c7e8](https://github.com/lusu007/dienstplan/commit/d64c7e8062443b613a11e6e92d8f22002979cce4))
* **android:** preserve release symbols and upload mappings ([#501](https://github.com/lusu007/dienstplan/issues/501)) ([00664ee](https://github.com/lusu007/dienstplan/commit/00664eeb7ccd22e9e304ae0d1228a543a7b0ac08))
* **android:** qualify window themes by API level ([#498](https://github.com/lusu007/dienstplan/issues/498)) ([e5b15a0](https://github.com/lusu007/dienstplan/commit/e5b15a02aed92cb902600b36ba1eddfa1d71836a))
* **android:** update build toolchain and lifecycle dependencies ([#504](https://github.com/lusu007/dienstplan/issues/504)) ([1a16d00](https://github.com/lusu007/dienstplan/commit/1a16d008dd7a8bed2585cc3b06d259b05705a941))
* **cache:** invalidate schedule ranges by exact configuration ([#507](https://github.com/lusu007/dienstplan/issues/507)) ([38c1916](https://github.com/lusu007/dienstplan/commit/38c1916c44366d63dc75e2444cf4901ca22c0f7a))
* **calendar:** clarify year picker navigation labels ([#516](https://github.com/lusu007/dienstplan/issues/516)) ([03bd30d](https://github.com/lusu007/dienstplan/commit/03bd30dfcc50539da413735a0689838fe128644e))
* **calendar:** load unvisited months between cached ranges ([#510](https://github.com/lusu007/dienstplan/issues/510)) ([0003553](https://github.com/lusu007/dienstplan/commit/00035530979d21620f4be3ed1504b86f27eb958d))
* **calendar:** preserve fresh schedule ranges and reuse month loads ([#509](https://github.com/lusu007/dienstplan/issues/509)) ([eacadb2](https://github.com/lusu007/dienstplan/commit/eacadb2f702bc5ffac38c80622a6b9eee33ec2c7))
* **calendar:** prevent overlapping rows in short month layouts ([#499](https://github.com/lusu007/dienstplan/issues/499)) ([7fdcb7b](https://github.com/lusu007/dienstplan/commit/7fdcb7bcd6f8544cefcf1b88a89eb4fd7977fcc4))
* **calendar:** respect reduced motion when paging years ([#517](https://github.com/lusu007/dienstplan/issues/517)) ([28d15cb](https://github.com/lusu007/dienstplan/commit/28d15cb23cddeff685929d0f1d0953bd0aff3781))
* **ci:** repair title checks and retry throttled Maven downloads ([#513](https://github.com/lusu007/dienstplan/issues/513)) ([3ba4e9e](https://github.com/lusu007/dienstplan/commit/3ba4e9e96b5abce713d9ce65460437d5bd30ce47))
* **ci:** verify optimized Android releases and 16 KB support ([#502](https://github.com/lusu007/dienstplan/issues/502)) ([e0357f1](https://github.com/lusu007/dienstplan/commit/e0357f1e06ec92c39ed045e8f046615ac17b2ec6))
* **deps:** remove unused local notifications plugin ([#497](https://github.com/lusu007/dienstplan/issues/497)) ([b912c7d](https://github.com/lusu007/dienstplan/commit/b912c7d67e74bcbcf1823e4afe8248981f8aa7b3))
* **graphics:** reduce prepared backdrop blur rasterization ([#506](https://github.com/lusu007/dienstplan/issues/506)) ([150c541](https://github.com/lusu007/dienstplan/commit/150c5411e32f9f687a943ea4caa6a367105a336d))
* **images:** decode logos at their rendered size ([#503](https://github.com/lusu007/dienstplan/issues/503)) ([f6f766c](https://github.com/lusu007/dienstplan/commit/f6f766c30cc47c4196e9ee39dfa8afeb4ae289f3))
* **release:** summarize in-app notes for 0.21.1 ([#521](https://github.com/lusu007/dienstplan/issues/521)) ([5e73785](https://github.com/lusu007/dienstplan/commit/5e73785ae730c233ee42b901bdcb608b42a04ea9))
* **settings:** expose calendar view selection ([#520](https://github.com/lusu007/dienstplan/issues/520)) ([b874efd](https://github.com/lusu007/dienstplan/commit/b874efd1059b07514789afae4d0e44092d401274))
* **settings:** preserve holiday selections across sheet restoration ([#511](https://github.com/lusu007/dienstplan/issues/511)) ([a7879f3](https://github.com/lusu007/dienstplan/commit/a7879f35e50ba587fc776da99c53c841fca1d79e))
* **settings:** return to setup after resetting app data ([#512](https://github.com/lusu007/dienstplan/issues/512)) ([b08be33](https://github.com/lusu007/dienstplan/commit/b08be33efba493831786d6a56645dc83edfb6a1e))
* **settings:** show open source above developer branding ([#505](https://github.com/lusu007/dienstplan/issues/505)) ([078824c](https://github.com/lusu007/dienstplan/commit/078824ce79de576cbbb36e7f3eb9a469fa369ff4))
* **setup:** preserve explicitly selected theme ([#514](https://github.com/lusu007/dienstplan/issues/514)) ([0589228](https://github.com/lusu007/dienstplan/commit/058922849394deb7a26df9add7447ea27e1a7828))
* **startup:** load school holidays without blocking the first frame ([#508](https://github.com/lusu007/dienstplan/issues/508)) ([f13faaa](https://github.com/lusu007/dienstplan/commit/f13faaa729955e7a4255abcd09d3a3bb08a4e5bc))
* **test:** make backdrop debounce checks deterministic ([#500](https://github.com/lusu007/dienstplan/issues/500)) ([28fe60b](https://github.com/lusu007/dienstplan/commit/28fe60b36b37f0cd033e0e37a7763adee00f69da))
* **ui:** reduce dark bottom sheet transparency ([#519](https://github.com/lusu007/dienstplan/issues/519)) ([ac69c8a](https://github.com/lusu007/dienstplan/commit/ac69c8adf42e464572bf3b761e3e8c938e03571a))

## [0.21.0](https://github.com/lusu007/dienstplan/compare/v0.20.0...v0.21.0) (2026-11-29)


### Features

* add linked Scelus branding to about and settings ([#488](https://github.com/lusu007/dienstplan/issues/488)) ([1006656](https://github.com/lusu007/dienstplan/commit/10066561bd9a13b5caff162630d857eda8ebef88))


### Bug Fixes

* **setup:** keep selection lists above fixed navigation ([#491](https://github.com/lusu007/dienstplan/issues/491)) ([ecdbd06](https://github.com/lusu007/dienstplan/commit/ecdbd066ee6cf618b22ec20cfd1b52b1b3887599))
* **ui:** unify settings page transitions ([#490](https://github.com/lusu007/dienstplan/issues/490)) ([a6f2af2](https://github.com/lusu007/dienstplan/commit/a6f2af207ff2ef9caacee8b08773ec92af4d6a99))

## [0.20.0](https://github.com/lusu007/dienstplan/compare/v0.19.2...v0.20.0) (2026-11-28)


### Features

* **ui:** add versioned update highlights and release history ([#486](https://github.com/lusu007/dienstplan/issues/486)) ([6095b76](https://github.com/lusu007/dienstplan/commit/6095b76e39ad216f58e7e8400fc5b7eda4ab4d1b))


### Bug Fixes

* **ui:** prevent calendar month title flicker on sheet dismissal ([#482](https://github.com/lusu007/dienstplan/issues/482)) ([e5d8243](https://github.com/lusu007/dienstplan/commit/e5d8243533143ee5410d06b172f3c5fd8741c893))

## [0.19.2](https://github.com/lusu007/dienstplan/compare/v0.19.1...v0.19.2) (2026-10-12)


### Bug Fixes

* **config:** capture dependencies before async initialization ([#452](https://github.com/lusu007/dienstplan/issues/452)) ([2586b26](https://github.com/lusu007/dienstplan/commit/2586b266bb3be4196a51779efa2f030bc5a99bfa))
* **database:** preserve settings across legacy schema upgrades ([#451](https://github.com/lusu007/dienstplan/issues/451)) ([650542a](https://github.com/lusu007/dienstplan/commit/650542ade137f0699c9c718be7aeb6c6851404e2))
* **settings:** ignore holiday selection after widget disposal ([#454](https://github.com/lusu007/dienstplan/issues/454)) ([252ac0f](https://github.com/lusu007/dienstplan/commit/252ac0fe709984ac04e6c4034e1fe8359f6c7cae))

## [0.19.1](https://github.com/lusu007/dienstplan/compare/v0.19.0...v0.19.1) (2026-10-11)


### Bug Fixes

* **ios:** declare purpose strings for linked photo APIs ([#449](https://github.com/lusu007/dienstplan/issues/449)) ([6ae81a9](https://github.com/lusu007/dienstplan/commit/6ae81a993001fab0cda051881307d4829bff3ba8))
* reduce whats-new dialog dismissal compositing ([#448](https://github.com/lusu007/dienstplan/issues/448)) ([1170cd0](https://github.com/lusu007/dienstplan/commit/1170cd0f4184f0c88762724f89f892322b70ab07))

## [0.19.0](https://github.com/lusu007/dienstplan/compare/v0.18.1...v0.19.0) (2026-10-11)


### Features

* **ui:** animate day paging and settings navigation ([#447](https://github.com/lusu007/dienstplan/issues/447)) ([a62687e](https://github.com/lusu007/dienstplan/commit/a62687e7700b1cb162d9a753c4287733a8ab76d4))


### Bug Fixes

* **ui:** respect Android system navigation insets ([#444](https://github.com/lusu007/dienstplan/issues/444)) ([f238f0d](https://github.com/lusu007/dienstplan/commit/f238f0d5d7b94da39004e53b2934b6a16b561076))


### Performance Improvements

* defer services list fade during sheet transitions ([#446](https://github.com/lusu007/dienstplan/issues/446)) ([ebb162d](https://github.com/lusu007/dienstplan/commit/ebb162deade9566564ee66284a9876e83b377cd3))

## [0.18.1](https://github.com/lusu007/dienstplan/compare/v0.18.0...v0.18.1) (2026-10-09)


### Bug Fixes

* **ui:** refresh what's new release highlights ([#443](https://github.com/lusu007/dienstplan/issues/443)) ([c20dd65](https://github.com/lusu007/dienstplan/commit/c20dd6587b1cb4603d859b99d2e8064bf263c747))
* **ui:** smooth glass bottom sheet transitions ([#441](https://github.com/lusu007/dienstplan/issues/441)) ([a5110cd](https://github.com/lusu007/dienstplan/commit/a5110cd23138d28f433974bc8bb0b32c4f176b89))

## [0.18.0](https://github.com/lusu007/dienstplan/compare/v0.17.4...v0.18.0) (2026-10-07)


### Features

* **calendar:** simplify personal duties and fix update dialog ([#436](https://github.com/lusu007/dienstplan/issues/436)) ([4f0efb6](https://github.com/lusu007/dienstplan/commit/4f0efb6be071b2f68b010eeb8ab0dde9ea3e4b02))
* standardize liquid glass UI and reorganize settings ([#431](https://github.com/lusu007/dienstplan/issues/431)) ([e96540c](https://github.com/lusu007/dienstplan/commit/e96540c4c7f5b18df29c6c07a11ae7aa04a8b027))


### Bug Fixes

* **schedule:** retain sub-notifiers during async operations ([#437](https://github.com/lusu007/dienstplan/issues/437)) ([8aed03a](https://github.com/lusu007/dienstplan/commit/8aed03accbb1a18d9efd1b64b3a357616a0ea14a))
* **ui:** improve glass consistency and light-mode usability ([#434](https://github.com/lusu007/dienstplan/issues/434)) ([5e1f862](https://github.com/lusu007/dienstplan/commit/5e1f86207c45bfed4bd5ff7cfc7046ae91ebb555))
* **ui:** resolve calendar, duty form and feedback usability issues ([#438](https://github.com/lusu007/dienstplan/issues/438)) ([30ec143](https://github.com/lusu007/dienstplan/commit/30ec14328b8686bbc6e9ed4a073cf7b17d783d7d))

## [0.17.4](https://github.com/lusu007/dienstplan/compare/v0.17.3...v0.17.4) (2026-07-12)


### Bug Fixes

* keep calendar duty chips in full view ([#423](https://github.com/lusu007/dienstplan/issues/423)) ([8f4ab16](https://github.com/lusu007/dienstplan/commit/8f4ab16a8a6b55f11f26464e53c6e2c691a86c1b))

## [0.17.3](https://github.com/lusu007/dienstplan/compare/v0.17.2...v0.17.3) (2026-06-28)


### Bug Fixes

* scope ios release signing ([#421](https://github.com/lusu007/dienstplan/issues/421)) ([dbe63e9](https://github.com/lusu007/dienstplan/commit/dbe63e9f34d2c4411b6eb9ae3a5c668bceaea365))

## [0.17.2](https://github.com/lusu007/dienstplan/compare/v0.17.1...v0.17.2) (2026-06-28)


### Bug Fixes

* restore release build outputs ([#419](https://github.com/lusu007/dienstplan/issues/419)) ([e88308e](https://github.com/lusu007/dienstplan/commit/e88308ee73457ca828bb339036f340dd4a16e67a))

## [0.17.1](https://github.com/lusu007/dienstplan/compare/v0.17.0...v0.17.1) (2026-06-27)


### Bug Fixes

* improve glass sheet performance and contrast ([#416](https://github.com/lusu007/dienstplan/issues/416)) ([7beaa86](https://github.com/lusu007/dienstplan/commit/7beaa86df5cea90147c2ae7766e0f2c8a6f554e7))
* update android gradle toolchain ([#418](https://github.com/lusu007/dienstplan/issues/418)) ([7a898e3](https://github.com/lusu007/dienstplan/commit/7a898e310b970fc4c54f96c19b3d0cc4b8413eef))

## [0.17.0](https://github.com/lusu007/dienstplan/compare/v0.16.0...v0.17.0) (2026-06-26)


### Features

* sentry android tombstone collection ([#402](https://github.com/lusu007/dienstplan/issues/402)) ([a9b56ac](https://github.com/lusu007/dienstplan/commit/a9b56ac8364584928c4bea342eaba88f64aeae66))


### Bug Fixes

* add missing contact feature to update notice ([#400](https://github.com/lusu007/dienstplan/issues/400)) ([ee5de4f](https://github.com/lusu007/dienstplan/commit/ee5de4fbcbe5b15ade19209cd5314732d6283a83))
* align partner chip height ([#405](https://github.com/lusu007/dienstplan/issues/405)) ([70e427f](https://github.com/lusu007/dienstplan/commit/70e427faba4228765c2645a3ca80bea9c7243315))
* **calendar:** load personal entries for focused and selected future-year ranges after save ([#403](https://github.com/lusu007/dienstplan/issues/403)) ([17c41a7](https://github.com/lusu007/dienstplan/commit/17c41a7465630fddf665caa314d29f29fd864446))
* improve bottom sheet performance ([#404](https://github.com/lusu007/dienstplan/issues/404)) ([446bec1](https://github.com/lusu007/dienstplan/commit/446bec14a98db0b5de10575815bccbd4574cbd85))
* improve calendar performance and cache correctness ([#406](https://github.com/lusu007/dienstplan/issues/406)) ([01307b7](https://github.com/lusu007/dienstplan/commit/01307b781c5af63ebf701fb8976b08f600cec4be))
* improve dark filter chip contrast ([#414](https://github.com/lusu007/dienstplan/issues/414)) ([0a3b56a](https://github.com/lusu007/dienstplan/commit/0a3b56a618dfebd76a86634ba40d17d2119d3045))
* reduce bottom sheet blur overhead ([#413](https://github.com/lusu007/dienstplan/issues/413)) ([c343898](https://github.com/lusu007/dienstplan/commit/c343898c0a9f0ac6310a0605c34776b74be3ca8f))

## [0.16.0](https://github.com/lusu007/dienstplan/compare/v0.15.2...v0.16.0) (2026-04-27)


### Features

* add appointment button in schedules bottom sheet ([#394](https://github.com/lusu007/dienstplan/issues/394)) ([2cb9e20](https://github.com/lusu007/dienstplan/commit/2cb9e2097dcf82665054b363ed08af4fa0bc0bf2))
* add compact duty group visibility toggle ([#383](https://github.com/lusu007/dienstplan/issues/383)) ([bf0ec90](https://github.com/lusu007/dienstplan/commit/bf0ec90dbffe44de619519ad5614433e85d59169))
* add sentry feedback ([#399](https://github.com/lusu007/dienstplan/issues/399)) ([ee1a131](https://github.com/lusu007/dienstplan/commit/ee1a131eece622652f2c7cdab1b8fe8c56e47e46))
* app redesign ([#378](https://github.com/lusu007/dienstplan/issues/378)) ([37e51f8](https://github.com/lusu007/dienstplan/commit/37e51f8243dfec7774585f766640982cababb288))
* consolidate glass design system ([#386](https://github.com/lusu007/dienstplan/issues/386)) ([eb80d86](https://github.com/lusu007/dienstplan/commit/eb80d86a46096f66d21f7aaa0acb8be314a48021))
* custom appointments ([#381](https://github.com/lusu007/dienstplan/issues/381)) ([83c1cef](https://github.com/lusu007/dienstplan/commit/83c1cefbda03ed3a768dcda6eac17f58a9577e8f))
* improve filter chips ([#389](https://github.com/lusu007/dienstplan/issues/389)) ([8e2f20a](https://github.com/lusu007/dienstplan/commit/8e2f20a5f08ae728bbd027d38edb3405e18562da))
* improve glass UI consistency ([#392](https://github.com/lusu007/dienstplan/issues/392)) ([f1c3aa2](https://github.com/lusu007/dienstplan/commit/f1c3aa24aa96f896a36aa306ec04c6ad1bef146d))
* improve glass UI consistency ([#392](https://github.com/lusu007/dienstplan/issues/392)) ([#393](https://github.com/lusu007/dienstplan/issues/393)) ([3a36d36](https://github.com/lusu007/dienstplan/commit/3a36d36b84c04f216ab74f7786fb7e0a6c8cdd2a))
* introduce compact view ([#382](https://github.com/lusu007/dienstplan/issues/382)) ([4674516](https://github.com/lusu007/dienstplan/commit/467451674e5f8a3a33ac2e83e9348a1db7e779c2))
* persist calender view mode over restarts ([#395](https://github.com/lusu007/dienstplan/issues/395)) ([e7e537b](https://github.com/lusu007/dienstplan/commit/e7e537b3f3489e9efbf3019e11e79f04bfcb1655))
* privacy policy screen ([#398](https://github.com/lusu007/dienstplan/issues/398)) ([acabc8a](https://github.com/lusu007/dienstplan/commit/acabc8a9ccd9c8e76b199df8311cd261c394008d))
* streamline design ([#384](https://github.com/lusu007/dienstplan/issues/384)) ([9bf4cd6](https://github.com/lusu007/dienstplan/commit/9bf4cd61fabb6d8aebdf6ef8a37383276b8e3242))
* update duty type names ([#391](https://github.com/lusu007/dienstplan/issues/391)) ([ffce4e1](https://github.com/lusu007/dienstplan/commit/ffce4e1a67a55361e310a4ca58b40ac5f0ce4265))
* whats new dialog ([#397](https://github.com/lusu007/dienstplan/issues/397)) ([e4062af](https://github.com/lusu007/dienstplan/commit/e4062af74c6cb9b985d3575bbac28df99d5be7b9))


### Bug Fixes

* little design improv ([#390](https://github.com/lusu007/dienstplan/issues/390)) ([ca84e17](https://github.com/lusu007/dienstplan/commit/ca84e179aa849e57955787dec6cdbdac47b07f98))
* make german the only locale ([#396](https://github.com/lusu007/dienstplan/issues/396)) ([0fbf9e7](https://github.com/lusu007/dienstplan/commit/0fbf9e7507a874afad22f181299fa9f8461f2a51))
* preserve calendar date when swiping schedule sheet ([#385](https://github.com/lusu007/dienstplan/issues/385)) ([19b54b2](https://github.com/lusu007/dienstplan/commit/19b54b2f72bbb6e2ada48a171abb52ef27589703))
* sync month picker after year selection ([#387](https://github.com/lusu007/dienstplan/issues/387)) ([e13e1c4](https://github.com/lusu007/dienstplan/commit/e13e1c462da757afea5e31573e18518bf163eb59))
* year month picker offest ([#388](https://github.com/lusu007/dienstplan/issues/388)) ([790d91b](https://github.com/lusu007/dienstplan/commit/790d91b32c3ac643e55d154dd0d07834c985d637))

## [0.15.2](https://github.com/lusu007/dienstplan/compare/v0.15.1...v0.15.2) (2026-04-11)


### Bug Fixes

* schedule and settings loading on startup ([#375](https://github.com/lusu007/dienstplan/issues/375)) ([ef9316f](https://github.com/lusu007/dienstplan/commit/ef9316f0c157393cdae3853691adb0f8551f3276))

## [0.15.1](https://github.com/lusu007/dienstplan/compare/v0.15.0...v0.15.1) (2026-04-09)


### Bug Fixes

* switch file open libr ([#371](https://github.com/lusu007/dienstplan/issues/371)) ([4d4065e](https://github.com/lusu007/dienstplan/commit/4d4065edc23725f89e093ea39495d222dbc7e031))

## [0.15.0](https://github.com/lusu007/dienstplan/compare/v0.14.0...v0.15.0) (2026-04-08)


### Features

* schedule export ([#369](https://github.com/lusu007/dienstplan/issues/369)) ([b92d768](https://github.com/lusu007/dienstplan/commit/b92d768eab115c25147c8c2a80369f744242a441))


### Bug Fixes

* improve code quality and perf improv ([#367](https://github.com/lusu007/dienstplan/issues/367)) ([195de8c](https://github.com/lusu007/dienstplan/commit/195de8c121fba22b7c2846dfa72bf0e9a284713c))
* improve generation and loading of schedules ([#368](https://github.com/lusu007/dienstplan/issues/368)) ([4fb25fa](https://github.com/lusu007/dienstplan/commit/4fb25fafbcf7a1fede44f0e7e8ea2b47400a2209))
* **schedule:** align cold start with visible calendar range ([#370](https://github.com/lusu007/dienstplan/issues/370)) ([2250359](https://github.com/lusu007/dienstplan/commit/22503591b08056c4d29ecf17c2d5eee8fd62b47c))
* update missing deps ([#365](https://github.com/lusu007/dienstplan/issues/365)) ([179379b](https://github.com/lusu007/dienstplan/commit/179379bf79ab875fc7297acb923901575eaba483))

## [0.14.0](https://github.com/lusu007/dienstplan/compare/v0.13.0...v0.14.0) (2025-12-24)


### Features

* Add 3 and 2 duties zd week to esd schedule config ([#356](https://github.com/lusu007/dienstplan/issues/356)) ([2634650](https://github.com/lusu007/dienstplan/commit/263465004b0f21d673af11c7d5ed8cd168113144))

## [0.13.0](https://github.com/lusu007/dienstplan/compare/v0.12.8...v0.13.0) (2025-10-21)


### Features

* Rework settings to use more user friendly bottom sheets ([#348](https://github.com/lusu007/dienstplan/issues/348)) ([de9e208](https://github.com/lusu007/dienstplan/commit/de9e20874f698fe76906d642a65f92a75d01e0c3))


### Bug Fixes

* deactivate color selection when no duty schedule is selected ([#350](https://github.com/lusu007/dienstplan/issues/350)) ([e64040e](https://github.com/lusu007/dienstplan/commit/e64040ebaadd2b019322e77e71badbb3ad200b7f))
* Do not change configs name ([#345](https://github.com/lusu007/dienstplan/issues/345)) ([b18599a](https://github.com/lusu007/dienstplan/commit/b18599a35cf12a3d050d8977bc2449cddedbb01b))
* Holiday state selection not saving settings ([#349](https://github.com/lusu007/dienstplan/issues/349)) ([49f0520](https://github.com/lusu007/dienstplan/commit/49f05208bd0270eb511e5e3377450595b45b3566))

## [0.12.8](https://github.com/lusu007/dienstplan/compare/v0.12.7...v0.12.8) (2025-10-16)


### Bug Fixes

* Address PlayConsole Recommendations ([#342](https://github.com/lusu007/dienstplan/issues/342)) ([14a8c20](https://github.com/lusu007/dienstplan/commit/14a8c20a8bec7df4ea5613a013c2d8ac3b347d41))
* make holidays smaller in duty list ([#344](https://github.com/lusu007/dienstplan/issues/344)) ([434f909](https://github.com/lusu007/dienstplan/commit/434f909e83594358b22de65a93d3517259779c8c))
* Remove dead code ([#339](https://github.com/lusu007/dienstplan/issues/339)) ([2a2ab81](https://github.com/lusu007/dienstplan/commit/2a2ab810657d067efc3ec5ae65f5fc1bd6282f97))
* update schedule file for Lehe/Geestemünde ([#343](https://github.com/lusu007/dienstplan/issues/343)) ([d03d7a9](https://github.com/lusu007/dienstplan/commit/d03d7a912c4ef715a978c6a2e3e4690f81cc8314))

## [0.12.7](https://github.com/lusu007/dienstplan/compare/v0.12.6...v0.12.7) (2025-10-11)


### Bug Fixes

* Invalidate schedule data when version changes ([#335](https://github.com/lusu007/dienstplan/issues/335)) ([2439b0b](https://github.com/lusu007/dienstplan/commit/2439b0ba9f61f75cb2e39d7d58e7d64c26c8d348))
* Make debug screen more readable and add schedule files section ([#338](https://github.com/lusu007/dienstplan/issues/338)) ([1040e02](https://github.com/lusu007/dienstplan/commit/1040e0289b6a16f79ff6c112868c151598c425c0))
* Remove unused created_by field from schedules ([#337](https://github.com/lusu007/dienstplan/issues/337)) ([f0406c3](https://github.com/lusu007/dienstplan/commit/f0406c38a7257ff7f5e192f143b176e8e24144e4))

## [0.12.6](https://github.com/lusu007/dienstplan/compare/v0.12.5...v0.12.6) (2025-10-10)


### Bug Fixes

* Invalidate cache when Dienstplan version changes ([#333](https://github.com/lusu007/dienstplan/issues/333)) ([8797da0](https://github.com/lusu007/dienstplan/commit/8797da0d8e6627f4100b42bd459593d566a7f77d))

## [0.12.5](https://github.com/lusu007/dienstplan/compare/v0.12.4...v0.12.5) (2025-10-10)


### Bug Fixes

* Correct wrong week offset for Leherheide schedule ([#329](https://github.com/lusu007/dienstplan/issues/329)) ([097269c](https://github.com/lusu007/dienstplan/commit/097269c47983989048e66b6c3298925443fba9f5))
* Improve setup spacing ([#331](https://github.com/lusu007/dienstplan/issues/331)) ([f7fa0fa](https://github.com/lusu007/dienstplan/commit/f7fa0fa3a97bfe88922b210912d6e6ab9fa31c3b))
* Scale draggable sheet ([#332](https://github.com/lusu007/dienstplan/issues/332)) ([74cc022](https://github.com/lusu007/dienstplan/commit/74cc02225f638b4e49da1b43f05ef51241cbd924))

## [0.12.4](https://github.com/lusu007/dienstplan/compare/v0.12.3...v0.12.4) (2025-10-09)


### Bug Fixes

* Debounce month navigation ([#326](https://github.com/lusu007/dienstplan/issues/326)) ([3a3fb9d](https://github.com/lusu007/dienstplan/commit/3a3fb9d9b76023a6aaa9f56c3ca822087c504b23))
* Make schedule list responsive ([#327](https://github.com/lusu007/dienstplan/issues/327)) ([00df14e](https://github.com/lusu007/dienstplan/commit/00df14ed8f4cd907ed4da64740cbeb0f05f04cf3))

## [0.12.3](https://github.com/lusu007/dienstplan/compare/v0.12.2...v0.12.3) (2025-10-09)


### Bug Fixes

* More performance improvements ([#324](https://github.com/lusu007/dienstplan/issues/324)) ([4d0b8fa](https://github.com/lusu007/dienstplan/commit/4d0b8fad41c55a959e0cd6382bcb2c3f5f33d26d))
* Offload heavy operations to isolate ([#325](https://github.com/lusu007/dienstplan/issues/325)) ([ccfd223](https://github.com/lusu007/dienstplan/commit/ccfd223a8c79f6b5be3129cf52fa2b80e8ad5cce))
* Upgrade dependencies ([#322](https://github.com/lusu007/dienstplan/issues/322)) ([2073694](https://github.com/lusu007/dienstplan/commit/2073694faa4c06894dba76fe5f10048c3b9d4ab4))

## [0.12.2](https://github.com/lusu007/dienstplan/compare/v0.12.1...v0.12.2) (2025-10-09)


### Bug Fixes

* Fix holiday color selection ([#318](https://github.com/lusu007/dienstplan/issues/318)) ([bbf9ab4](https://github.com/lusu007/dienstplan/commit/bbf9ab4897c87eb2872c785e303b8059d1b1e263))
* Improve loading performance ([#321](https://github.com/lusu007/dienstplan/issues/321)) ([6ab5f5e](https://github.com/lusu007/dienstplan/commit/6ab5f5e70c8c5f9218ef5f9527e7124aacbe131e))
* Improve month switch performance ([#317](https://github.com/lusu007/dienstplan/issues/317)) ([d432afa](https://github.com/lusu007/dienstplan/commit/d432afaf73f1da89d2798b677a4e37f2c6b71357))

## [0.12.1](https://github.com/lusu007/dienstplan/compare/v0.12.0...v0.12.1) (2025-10-08)


### Bug Fixes

* Duty group selection in setup is now working correctly ([#315](https://github.com/lusu007/dienstplan/issues/315)) ([923ec53](https://github.com/lusu007/dienstplan/commit/923ec53291d4b5225c69af2373d355514fa4c54f))
* Improve performance ([#314](https://github.com/lusu007/dienstplan/issues/314)) ([b3ddc87](https://github.com/lusu007/dienstplan/commit/b3ddc87ac55697c4890abb77c6eccc1632e9c1d7))

## [0.12.0](https://github.com/lusu007/dienstplan/compare/v0.11.0...v0.12.0) (2025-09-27)


### Features

* Add filter to Dienstplan selection ([#299](https://github.com/lusu007/dienstplan/issues/299)) ([d0bb960](https://github.com/lusu007/dienstplan/commit/d0bb96061064c2d01a100169230f826e1d191cab))
* Add new schedules for OPB Bremenhaven ([#298](https://github.com/lusu007/dienstplan/issues/298)) ([66b1e14](https://github.com/lusu007/dienstplan/commit/66b1e14b0e61f97da3168d33c2183e508ca192dd))
* Add school holidays ([#303](https://github.com/lusu007/dienstplan/issues/303)) ([cb915f5](https://github.com/lusu007/dienstplan/commit/cb915f5ab401d69b5bf0b3a91294663995b083bb))
* Show holidays in duty list ([#309](https://github.com/lusu007/dienstplan/issues/309)) ([55cac2f](https://github.com/lusu007/dienstplan/commit/55cac2f047132e3d6751057ff432a9be0fc1779b))


### Bug Fixes

* Add credits to the README and about screen ([#312](https://github.com/lusu007/dienstplan/issues/312)) ([16811a8](https://github.com/lusu007/dienstplan/commit/16811a85484943de65ce30409eb6c676e6a3ad38))
* Also show school public holidays in the calendar ([#310](https://github.com/lusu007/dienstplan/issues/310)) ([a2a5f9d](https://github.com/lusu007/dienstplan/commit/a2a5f9d3b9f2b4f75add7bbf86079ce2be7eb63a))
* Correctly apply changed accent color to holidays ([#308](https://github.com/lusu007/dienstplan/issues/308)) ([b76c878](https://github.com/lusu007/dienstplan/commit/b76c87853c55a80940d6ceddf322cdb06af4c7b9))
* Correctly space chips in calendar day ([#307](https://github.com/lusu007/dienstplan/issues/307)) ([9bbad92](https://github.com/lusu007/dienstplan/commit/9bbad9269e330ee37dd5992bc07f1fa1ca8fdb82))
* Fix multiple issues introduced with new notifier setup ([#295](https://github.com/lusu007/dienstplan/issues/295)) ([60dbeba](https://github.com/lusu007/dienstplan/commit/60dbebad0d0fc876c7d08c42127f06611db229ff))
* Fix z-index of cards to prevent overlapping ([#297](https://github.com/lusu007/dienstplan/issues/297)) ([7d4fd3b](https://github.com/lusu007/dienstplan/commit/7d4fd3ba897e871cf16acceab54b593f046363c2))
* Improve settings page design ([#311](https://github.com/lusu007/dienstplan/issues/311)) ([da95f87](https://github.com/lusu007/dienstplan/commit/da95f87c7c1ec2fb27584459b33544018c45a0a0))
* Improve spacing in setup UI ([#300](https://github.com/lusu007/dienstplan/issues/300)) ([2c69d8e](https://github.com/lusu007/dienstplan/commit/2c69d8eff5f3e585020d2a0d07f818fec5862c44))
* Load holidays when changing year ([#306](https://github.com/lusu007/dienstplan/issues/306)) ([efe7518](https://github.com/lusu007/dienstplan/commit/efe75185ac6f22bc65ab9e83e376aa10537cdc6e))
* Loading schedules for expanded range ([#305](https://github.com/lusu007/dienstplan/issues/305)) ([c3eef42](https://github.com/lusu007/dienstplan/commit/c3eef4270c93ffbb46035ac9e6eca668f9e63a3b))
* refine features section ([#313](https://github.com/lusu007/dienstplan/issues/313)) ([99e2984](https://github.com/lusu007/dienstplan/commit/99e298408c9cdd7c9f9fd1a563e93048791a71ce))

## [0.11.0](https://github.com/lusu007/dienstplan/compare/v0.10.5...v0.11.0) (2025-09-15)


### Features

* Add 2-Schicht 5-Tage plan ([#289](https://github.com/lusu007/dienstplan/issues/289)) ([e36bed8](https://github.com/lusu007/dienstplan/commit/e36bed825f392d6c311679e856cc7a6d9e1372aa))


### Bug Fixes

* Correctly update subtitle in button when changing calendar format ([#287](https://github.com/lusu007/dienstplan/issues/287)) ([bcce1e1](https://github.com/lusu007/dienstplan/commit/bcce1e15af487eead25686b9306b1540ad24a8f6))
* Improve state and component management ([#291](https://github.com/lusu007/dienstplan/issues/291)) ([b0bbd60](https://github.com/lusu007/dienstplan/commit/b0bbd60e38175b8ce459577c37b15b838b6830f3))
* Memoize calendar day calculations ([#294](https://github.com/lusu007/dienstplan/issues/294)) ([1bfe5ca](https://github.com/lusu007/dienstplan/commit/1bfe5ca22a5d819ac8be781127c2e05a0bb89a44))
* Remove gesture to change calendar format ([#292](https://github.com/lusu007/dienstplan/issues/292)) ([8e5149f](https://github.com/lusu007/dienstplan/commit/8e5149f3b7e3d6fef3e22046489b46208bbd4611))
* Remove unused code ([#293](https://github.com/lusu007/dienstplan/issues/293)) ([f63506e](https://github.com/lusu007/dienstplan/commit/f63506eda44f04fbf0589f871af079348ee24546))

## [0.10.5](https://github.com/lusu007/dienstplan/compare/v0.10.4...v0.10.5) (2025-09-14)


### Bug Fixes

* Rollback buildscript ([#285](https://github.com/lusu007/dienstplan/issues/285)) ([ba4e15c](https://github.com/lusu007/dienstplan/commit/ba4e15ced8b81d978a2a8ecb5782304c41ff5380))

## [0.10.4](https://github.com/lusu007/dienstplan/compare/v0.10.3...v0.10.4) (2025-09-13)


### Bug Fixes

* Modify buildscripts to fix pipeline issue ([#283](https://github.com/lusu007/dienstplan/issues/283)) ([19b7759](https://github.com/lusu007/dienstplan/commit/19b775932039ad70b68cebf692646d21f910eaa1))

## [0.10.3](https://github.com/lusu007/dienstplan/compare/v0.10.2...v0.10.3) (2025-09-13)


### Bug Fixes

* Bump tools version ([#281](https://github.com/lusu007/dienstplan/issues/281)) ([a7f2d01](https://github.com/lusu007/dienstplan/commit/a7f2d01b1605e55db38abd9ab4c2d01bf12d82d8))

## [0.10.2](https://github.com/lusu007/dienstplan/compare/v0.10.1...v0.10.2) (2025-09-13)


### Bug Fixes

* Remove label script ([#280](https://github.com/lusu007/dienstplan/issues/280)) ([a4cfbc7](https://github.com/lusu007/dienstplan/commit/a4cfbc76ba75f859d4b241f2e75a196c4fd292c8))
* Update NDK version to latest stable ([#277](https://github.com/lusu007/dienstplan/issues/277)) ([f6825d5](https://github.com/lusu007/dienstplan/commit/f6825d5955a526edbd0afe99b189d61323f812a8))

## [0.10.1](https://github.com/lusu007/dienstplan/compare/v0.10.0...v0.10.1) (2025-09-13)


### Bug Fixes

* Use correct jvm toolchain version ([#275](https://github.com/lusu007/dienstplan/issues/275)) ([20e6bbd](https://github.com/lusu007/dienstplan/commit/20e6bbd3f935d231344bf1fd319db3c2c0f33f18))

## [0.10.0](https://github.com/lusu007/dienstplan/compare/v0.9.3...v0.10.0) (2025-09-13)


### Features

* Make calendar layout more eye friendly ([#268](https://github.com/lusu007/dienstplan/issues/268)) ([922a09b](https://github.com/lusu007/dienstplan/commit/922a09ba744bd4f7927cdddc34546ebe51c21db8))


### Bug Fixes

* Improve schedule file migration ([#266](https://github.com/lusu007/dienstplan/issues/266)) ([afe0e95](https://github.com/lusu007/dienstplan/commit/afe0e95779f8930460fe61865af66e772f1f976f))
* Upgrade Android plugin to support 16kb page size ([#272](https://github.com/lusu007/dienstplan/issues/272)) ([a790e65](https://github.com/lusu007/dienstplan/commit/a790e65b2c82f400214362551e037a6afac96812))

## [0.9.3](https://github.com/lusu007/dienstplan/compare/v0.9.2...v0.9.3) (2025-08-25)


### Bug Fixes

* Add settings footer back into settings screen ([#264](https://github.com/lusu007/dienstplan/issues/264)) ([bc74a0a](https://github.com/lusu007/dienstplan/commit/bc74a0a6a366d4d87b8ec034009b15a47ea10374))
* Cleanup old schedules files on version update ([#262](https://github.com/lusu007/dienstplan/issues/262)) ([f0d1575](https://github.com/lusu007/dienstplan/commit/f0d157584cb2f8a4cb09356f07fed709e5e246a6))

## [0.9.2](https://github.com/lusu007/dienstplan/compare/v0.9.1...v0.9.2) (2025-08-23)


### Bug Fixes

* Invalidate old schedules and generate new ones on version change ([#259](https://github.com/lusu007/dienstplan/issues/259)) ([b405466](https://github.com/lusu007/dienstplan/commit/b405466930b368bb0f0ab73fafeb1452ced4e4ab))

## [0.9.1](https://github.com/lusu007/dienstplan/compare/v0.9.0...v0.9.1) (2025-08-23)


### Bug Fixes

* Formatting is not valid in some files ([#251](https://github.com/lusu007/dienstplan/issues/251)) ([f4e6252](https://github.com/lusu007/dienstplan/commit/f4e6252fa1b7a1e85f66448adee4f542c9454e2f))
* Sharing App into WhatsApp status is possible ([#252](https://github.com/lusu007/dienstplan/issues/252)) ([911cd0f](https://github.com/lusu007/dienstplan/commit/911cd0fde7326a156d1e4d420ef9315d43292272))
* UI hides behind Android navigation pane ([#249](https://github.com/lusu007/dienstplan/issues/249)) ([63dc70e](https://github.com/lusu007/dienstplan/commit/63dc70e33768402d6030ed39a39ecd3d977bf019))
* Verkehrszug and Ostzug have the same pattern ([#258](https://github.com/lusu007/dienstplan/issues/258)) ([427286a](https://github.com/lusu007/dienstplan/commit/427286a6007fd984ab39d1da093295966590e968))

## [0.9.0](https://github.com/lusu007/dienstplan/compare/v0.8.1...v0.9.0) (2025-08-18)


### Features

* Add police authorities ([#241](https://github.com/lusu007/dienstplan/issues/241)) ([e92a43f](https://github.com/lusu007/dienstplan/commit/e92a43f189407562a1e39e9c69bd98ec167ea9b7))


### Bug Fixes

* Safe cast Strings and Ints ([#239](https://github.com/lusu007/dienstplan/issues/239)) ([251fb27](https://github.com/lusu007/dienstplan/commit/251fb277862d70aae0d28e3eb434aec7cb02f3e1))
* Use correct store links ([#242](https://github.com/lusu007/dienstplan/issues/242)) ([b30705b](https://github.com/lusu007/dienstplan/commit/b30705bbb94c0829f1b40f75b49bcd1f24af9cab))

## [0.8.1](https://github.com/lusu007/dienstplan/compare/v0.8.0...v0.8.1) (2025-08-13)


### Bug Fixes

* Migration from 0.7.2 to 0.8.0 wasnt possible ([#237](https://github.com/lusu007/dienstplan/issues/237)) ([f83631b](https://github.com/lusu007/dienstplan/commit/f83631b51b7b9128538552a38aea252eb5abc49f))

## [0.8.0](https://github.com/lusu007/dienstplan/compare/v0.7.2...v0.8.0) (2025-08-13)


### Features

* Accent color for own duty schedule ([#226](https://github.com/lusu007/dienstplan/issues/226)) ([efe4747](https://github.com/lusu007/dienstplan/commit/efe4747470507a8bb7856e08e3bd578869705738))
* Add contribute button to settings page ([#225](https://github.com/lusu007/dienstplan/issues/225)) ([998e4f3](https://github.com/lusu007/dienstplan/commit/998e4f3a8d5a00e11ca9a18c8da336633540c304))
* Add partner duty group ([#222](https://github.com/lusu007/dienstplan/issues/222)) ([aecd1a7](https://github.com/lusu007/dienstplan/commit/aecd1a79208f951e7b04c886f78ce7ff21479b20))
* Add share app feature ([#195](https://github.com/lusu007/dienstplan/issues/195)) ([03afcba](https://github.com/lusu007/dienstplan/commit/03afcba980fb430f6bd11aa3952029ee548777f6))
* Dark mode ([#221](https://github.com/lusu007/dienstplan/issues/221)) ([17ac95e](https://github.com/lusu007/dienstplan/commit/17ac95e722712a58cd267b013b83b3dc9b8f57c3))
* Implement generic error handling ([#211](https://github.com/lusu007/dienstplan/issues/211)) ([b2dda2b](https://github.com/lusu007/dienstplan/commit/b2dda2b5a56f6c274c6394515919266852a398aa))
* Implement new state management with riverpod ([#205](https://github.com/lusu007/dienstplan/issues/205)) ([ad8602e](https://github.com/lusu007/dienstplan/commit/ad8602e36f71038315f8c11151fe4f3af9d13d1f))
* Revamp setup process ([#228](https://github.com/lusu007/dienstplan/issues/228)) ([ec1668c](https://github.com/lusu007/dienstplan/commit/ec1668c2e172cbbfeb41896c50e195d23c169515))
* Rework database service ([#219](https://github.com/lusu007/dienstplan/issues/219)) ([249d7db](https://github.com/lusu007/dienstplan/commit/249d7db4eaab8961261854d797f447bcf808a873))
* Use auto-route for routing ([#207](https://github.com/lusu007/dienstplan/issues/207)) ([cf12293](https://github.com/lusu007/dienstplan/commit/cf12293f9cfbdb2a07d13008e3382d827f2ab7e5))
* Use code generation in doamin layer ([#210](https://github.com/lusu007/dienstplan/issues/210)) ([9c08524](https://github.com/lusu007/dienstplan/commit/9c08524033072a9d735ab4b39cf842a0be8df043))


### Bug Fixes

* Dont keep every service alive ([#215](https://github.com/lusu007/dienstplan/issues/215)) ([811d74c](https://github.com/lusu007/dienstplan/commit/811d74c5eee5d323861d17c07c1bc4add375487e))
* Dont load multiple sentry instances ([#217](https://github.com/lusu007/dienstplan/issues/217)) ([a401844](https://github.com/lusu007/dienstplan/commit/a401844bb831f93ccd945201fbfba1e10182e752))
* extract magic strings and numbers ([#209](https://github.com/lusu007/dienstplan/issues/209)) ([c711173](https://github.com/lusu007/dienstplan/commit/c7111735184ab20fdee456f44eb8360c60b193c4))
* Fix multiple issues with dark mode and dialogs ([#227](https://github.com/lusu007/dienstplan/issues/227)) ([9259db7](https://github.com/lusu007/dienstplan/commit/9259db771c96055d69bfe0cb6748a8d40a2f2839))
* Make notifier more slim ([#208](https://github.com/lusu007/dienstplan/issues/208)) ([71f4771](https://github.com/lusu007/dienstplan/commit/71f47717f46319e3408ba0276ed8b18aa3acf66a))
* Make settings screen modular ([#216](https://github.com/lusu007/dienstplan/issues/216)) ([2a393ce](https://github.com/lusu007/dienstplan/commit/2a393cef9b184ef7ea3819b31d9395221acca7a6))
* more optimizations ([#220](https://github.com/lusu007/dienstplan/issues/220)) ([8bd61e1](https://github.com/lusu007/dienstplan/commit/8bd61e12f669bb696e0030937c9f0a6a70bb51af))
* Multiple small improvements ([#218](https://github.com/lusu007/dienstplan/issues/218)) ([84bd2d3](https://github.com/lusu007/dienstplan/commit/84bd2d3468b00b3471acf147f01320d14352443e))
* Optimize indices ([#202](https://github.com/lusu007/dienstplan/issues/202)) ([7435e4c](https://github.com/lusu007/dienstplan/commit/7435e4c1e4fd319e7c0427e9324843d05166afca))
* Optimize schedule loading ([#198](https://github.com/lusu007/dienstplan/issues/198)) ([0f3ff66](https://github.com/lusu007/dienstplan/commit/0f3ff6697148e0b712b6039b3c3240c87bd835a9))
* Optimze with debouncing ([#203](https://github.com/lusu007/dienstplan/issues/203)) ([f3dd183](https://github.com/lusu007/dienstplan/commit/f3dd1831ba4da635432d57f7204b42dbec6a6c98))
* optmize indexes ([#204](https://github.com/lusu007/dienstplan/issues/204)) ([23b3a3c](https://github.com/lusu007/dienstplan/commit/23b3a3c59a33b56c87dc911894ec17c84ac4728b))
* Properly generate schedules for past days ([#197](https://github.com/lusu007/dienstplan/issues/197)) ([f3ecff0](https://github.com/lusu007/dienstplan/commit/f3ecff08b03ecc1efa120b44b7fde26d45c32a4d))
* Reduce amount of widget rebuilds ([#201](https://github.com/lusu007/dienstplan/issues/201)) ([1e56574](https://github.com/lusu007/dienstplan/commit/1e565744bd74bb6966502658125d08dcf2c8b462))
* Remove some quirks and flickers in theme selection ([#223](https://github.com/lusu007/dienstplan/issues/223)) ([0f1601b](https://github.com/lusu007/dienstplan/commit/0f1601b4e9e773fa66bd717949ae519e640ad9ec))
* replace GetIt/Provider with Riverpod DI and state management ([#214](https://github.com/lusu007/dienstplan/issues/214)) ([2d87ccf](https://github.com/lusu007/dienstplan/commit/2d87ccfc18c70df69373d39bb8e6364948adac60))
* Sentry settings are now toggable again ([#232](https://github.com/lusu007/dienstplan/issues/232)) ([026ba6b](https://github.com/lusu007/dienstplan/commit/026ba6b99c9f9af5e3129c0b86bbf51ca343fbd1))
* Show current date on startup ([#200](https://github.com/lusu007/dienstplan/issues/200)) ([7d5d347](https://github.com/lusu007/dienstplan/commit/7d5d34712f57dc2eb24b88bc7a6cfb1634ea91b2))
* Some fixes ([#224](https://github.com/lusu007/dienstplan/issues/224)) ([a272a1e](https://github.com/lusu007/dienstplan/commit/a272a1e84bbb7eae4fbc62b30c55df9b3b58c50e))
* Switch DI to riverpod ([#206](https://github.com/lusu007/dienstplan/issues/206)) ([42bcd92](https://github.com/lusu007/dienstplan/commit/42bcd92e52854dc7593bbc2500b07609a28f0c94))
* Use correct title in calendar screen ([#230](https://github.com/lusu007/dienstplan/issues/230)) ([7cd9742](https://github.com/lusu007/dienstplan/commit/7cd97420b1a02d5481f9fffcbb1cd6b8f539a923))
* Use riverpod and freezed for setup ([#229](https://github.com/lusu007/dienstplan/issues/229)) ([2cf18c2](https://github.com/lusu007/dienstplan/commit/2cf18c2d15c949b9a88b071faded85169d697c45))

## [0.7.2](https://github.com/lusu007/dienstplan/compare/v0.7.1...v0.7.2) (2025-07-30)


### Bug Fixes

* Add encryption compliance to iOS app ([#194](https://github.com/lusu007/dienstplan/issues/194)) ([d15b950](https://github.com/lusu007/dienstplan/commit/d15b950ca661df5af974c25253c35a510afb9f12))
* When changing the calendar format, the selected was changed to the first day of the month ([#192](https://github.com/lusu007/dienstplan/issues/192)) ([3f91f87](https://github.com/lusu007/dienstplan/commit/3f91f877bae4c4ae3de56f55c91ce0fa2b520b2e))

## [0.7.1](https://github.com/lusu007/dienstplan/compare/v0.7.0...v0.7.1) (2025-07-30)


### Bug Fixes

* Lock app orientation to portrait ([#190](https://github.com/lusu007/dienstplan/issues/190)) ([d17f0f3](https://github.com/lusu007/dienstplan/commit/d17f0f331b7f62f1d909aad492e85d63d1968307))

## [0.7.0](https://github.com/lusu007/dienstplan/compare/v0.6.0...v0.7.0) (2025-07-30)


### Features

* Improve settings screen ([#189](https://github.com/lusu007/dienstplan/issues/189)) ([51174a6](https://github.com/lusu007/dienstplan/commit/51174a6607ed94e28e49162c520fa83320524297))
* Make duty name more user friendly ([#187](https://github.com/lusu007/dienstplan/issues/187)) ([5f745f6](https://github.com/lusu007/dienstplan/commit/5f745f65e6e121f60faa600199023d7746c86519))

## [0.6.0](https://github.com/lusu007/dienstplan/compare/v0.5.1...v0.6.0) (2025-07-29)


### Features

* Database migration of old versions ([#183](https://github.com/lusu007/dienstplan/issues/183)) ([a2828f8](https://github.com/lusu007/dienstplan/commit/a2828f8e856a6adecdcb6129dfa63fe60008046b))
* Make wording in setup screen more personal ([#180](https://github.com/lusu007/dienstplan/issues/180)) ([0115cc3](https://github.com/lusu007/dienstplan/commit/0115cc31e07d2ce071881f99562d8da2cd9f3f64))
* Rename preferred_duty_group to my_duty_group to improve UX ([#179](https://github.com/lusu007/dienstplan/issues/179)) ([603aa43](https://github.com/lusu007/dienstplan/commit/603aa43d5e54e4fa14b08a9346d6d271f3cb8b79))
* Rework README.md ([#186](https://github.com/lusu007/dienstplan/issues/186)) ([d671248](https://github.com/lusu007/dienstplan/commit/d671248b571f353c11c98c59ac3e47dcab694dec))
* Send logs to sentry if enabled ([#182](https://github.com/lusu007/dienstplan/issues/182)) ([2b95dbd](https://github.com/lusu007/dienstplan/commit/2b95dbd3fb8f4e8949f7a2b8c8ae21dbd6904980))


### Bug Fixes

* Chips are flickering when filtering the schedule list ([#176](https://github.com/lusu007/dienstplan/issues/176)) ([5474935](https://github.com/lusu007/dienstplan/commit/547493582f1b42221b6fcbb7ef64f2dba6c282a2))
* Don't show skeleton on filter status text ([#168](https://github.com/lusu007/dienstplan/issues/168)) ([bcd27cb](https://github.com/lusu007/dienstplan/commit/bcd27cba489d0a7287c62d784b4e9285085858f5))
* Generation of far away dates ([#184](https://github.com/lusu007/dienstplan/issues/184)) ([99ef2cf](https://github.com/lusu007/dienstplan/commit/99ef2cfa4f2e14fe6f0a35e6db1bdb210dc9f8c0))
* Implement correct behavior for drag on calendar ([#174](https://github.com/lusu007/dienstplan/issues/174)) ([1daf6f6](https://github.com/lusu007/dienstplan/commit/1daf6f65e42d57d39f02010e03b5b6d4bf5b275f))
* Implement settings cache ([#173](https://github.com/lusu007/dienstplan/issues/173)) ([407d396](https://github.com/lusu007/dienstplan/commit/407d3965d0967fa8ae03aeb5e7e729afeb06641d))
* Language switching ([#181](https://github.com/lusu007/dienstplan/issues/181)) ([85e9054](https://github.com/lusu007/dienstplan/commit/85e9054c8eafac35f3ff3069542058cfd60b5737))
* Optimize main.dart ([#169](https://github.com/lusu007/dienstplan/issues/169)) ([5f30ea4](https://github.com/lusu007/dienstplan/commit/5f30ea4b90a0789f7043a58506f42c61bd1d750e))
* Optimize Sentry config for production ([#166](https://github.com/lusu007/dienstplan/issues/166)) ([06bd8f2](https://github.com/lusu007/dienstplan/commit/06bd8f2c4099117279fa1124651b1e323c9eab8f))
* Reloading issues in the calendar date selector ([#177](https://github.com/lusu007/dienstplan/issues/177)) ([12a7407](https://github.com/lusu007/dienstplan/commit/12a74078aaaa5c91f9cb155eb9ea8c43c5fb84eb))
* Remove animations from the calendar and schedule list ([#178](https://github.com/lusu007/dienstplan/issues/178)) ([3771b3b](https://github.com/lusu007/dienstplan/commit/3771b3b3ae7a1c4d1bffff0a5f9a46e1f2f22ba7))
* Remove drag effect on filter status text ([#172](https://github.com/lusu007/dienstplan/issues/172)) ([88b29c3](https://github.com/lusu007/dienstplan/commit/88b29c377dc803989151e4e40e3b043613a0a698))
* Remove filter status text skeleton ([#175](https://github.com/lusu007/dienstplan/issues/175)) ([c2f3ee2](https://github.com/lusu007/dienstplan/commit/c2f3ee2a29b04160827c60fe8f2d43f172496b3d))
* Show year in date selector ([#167](https://github.com/lusu007/dienstplan/issues/167)) ([3cc360b](https://github.com/lusu007/dienstplan/commit/3cc360b95255ca7ed9b8a25d70ab13535e8ac0ad))
* Today button had to be pressed twice to go to today ([#185](https://github.com/lusu007/dienstplan/issues/185)) ([36bf1b9](https://github.com/lusu007/dienstplan/commit/36bf1b9a8fa44bcf3e1b1f14b4720dce51e103aa))
* Translate close button in app dialog ([#170](https://github.com/lusu007/dienstplan/issues/170)) ([8d9ccf7](https://github.com/lusu007/dienstplan/commit/8d9ccf72f3b45f95566554d9316541e77ba03a43))
* Update date in schedule list header ([#164](https://github.com/lusu007/dienstplan/issues/164)) ([01754ac](https://github.com/lusu007/dienstplan/commit/01754acaba0fabd5c208bd52630950a882c71745))

## [0.5.1](https://github.com/lusu007/dienstplan/compare/v0.5.0...v0.5.1) (2025-07-19)


### Bug Fixes

* Fix iPad orientation ([#162](https://github.com/lusu007/dienstplan/issues/162)) ([488c167](https://github.com/lusu007/dienstplan/commit/488c167706151dd6357cfb76b825a46146c279f3))

## [0.5.0](https://github.com/lusu007/dienstplan/compare/v0.4.41...v0.5.0) (2025-07-19)


### Features

* Add animated calendar day builder ([#152](https://github.com/lusu007/dienstplan/issues/152)) ([7b45f31](https://github.com/lusu007/dienstplan/commit/7b45f3148707b4c68b5922e8e9e47afaaf5ef9e5))
* Add month and year picker to make it easier to select a date ([#142](https://github.com/lusu007/dienstplan/issues/142)) ([a420967](https://github.com/lusu007/dienstplan/commit/a4209678df028760ceed41380be0a6d38454d46e))
* Add skeleton loader for settings screen ([#156](https://github.com/lusu007/dienstplan/issues/156)) ([52f5bde](https://github.com/lusu007/dienstplan/commit/52f5bde60c2eee463fa1402ee22b375b21c90ca8))
* Add skeleton to calendar screen and optimize splash screen ([#160](https://github.com/lusu007/dienstplan/issues/160)) ([ab08f3e](https://github.com/lusu007/dienstplan/commit/ab08f3e583820ed0827530175a2f1b3eb2a1425b))
* data backend rewrite ([#154](https://github.com/lusu007/dienstplan/issues/154)) ([3163fae](https://github.com/lusu007/dienstplan/commit/3163fae67f67f9d7209632c32536461f87da33fb))
* Improve schedule list view and add filter status text ([#150](https://github.com/lusu007/dienstplan/issues/150)) ([a02835a](https://github.com/lusu007/dienstplan/commit/a02835a59755a8344015bf4c22a05701bd2b51b4))
* Make it possible to disable Sentry ([#147](https://github.com/lusu007/dienstplan/issues/147)) ([5f7c799](https://github.com/lusu007/dienstplan/commit/5f7c79981b3a62e25920d92ee169260381eb7a17))
* Make UI more compact and consistent ([#149](https://github.com/lusu007/dienstplan/issues/149)) ([29a7c12](https://github.com/lusu007/dienstplan/commit/29a7c12434167c7d1d98a74939bad192e4f7ca9f))
* Optimize UX/UI of dialogs and first time setup screen ([#148](https://github.com/lusu007/dienstplan/issues/148)) ([062be7e](https://github.com/lusu007/dienstplan/commit/062be7e66651b79ecd495bf83930331b07c3f673))
* Update app icon and splash screen ([#153](https://github.com/lusu007/dienstplan/issues/153)) ([ff6b57e](https://github.com/lusu007/dienstplan/commit/ff6b57eea987c39dbe691365ec34206551542dc2))


### Bug Fixes

* Add sentry error tracking ([#141](https://github.com/lusu007/dienstplan/issues/141)) ([1da740f](https://github.com/lusu007/dienstplan/commit/1da740fed3660e08274836e0356e45d3e91c4597))
* Cleanup unused files ([#151](https://github.com/lusu007/dienstplan/issues/151)) ([ca5487d](https://github.com/lusu007/dienstplan/commit/ca5487d1179eecb7fe4043f0898fce75085cc2e1))
* Correctly set year in date switcher ([#146](https://github.com/lusu007/dienstplan/issues/146)) ([8936621](https://github.com/lusu007/dienstplan/commit/89366210de398fa20c9329be8d169ac8145c1f85))
* Equal spacing between header and calendar and sheet ([#144](https://github.com/lusu007/dienstplan/issues/144)) ([5e07456](https://github.com/lusu007/dienstplan/commit/5e07456062a466289451249ed2682098dac16ac4))
* Fix loading in non-generated schedules ([#161](https://github.com/lusu007/dienstplan/issues/161)) ([91ad209](https://github.com/lusu007/dienstplan/commit/91ad209ff99851eec9b006787571244d22670724))
* Keep current selected month +-1 loaded ([#158](https://github.com/lusu007/dienstplan/issues/158)) ([5924c58](https://github.com/lusu007/dienstplan/commit/5924c587de41489781d80a2ec7ea9eb95602980e))
* Keep current selected month +-1 loaded when using date switcher ([#159](https://github.com/lusu007/dienstplan/issues/159)) ([412e828](https://github.com/lusu007/dienstplan/commit/412e82808dd6924806f3d152ba44587f49243f15))
* Optimize pregeneration logic ([#145](https://github.com/lusu007/dienstplan/issues/145)) ([63bc318](https://github.com/lusu007/dienstplan/commit/63bc318b3f656a7b5089072f02a3441474e166eb))
* Prevent a refreshing before element is loaded ([#155](https://github.com/lusu007/dienstplan/issues/155)) ([ef658bd](https://github.com/lusu007/dienstplan/commit/ef658bd88bd4c4a272923234ea1767cd999e4ea7))
* Remove landscape layout and fix app in portrait mode ([#143](https://github.com/lusu007/dienstplan/issues/143)) ([6c59f24](https://github.com/lusu007/dienstplan/commit/6c59f2445f0abdc895ce45d0736917e6c0e3ceeb))
* Rename IPA for Release Asset ([#138](https://github.com/lusu007/dienstplan/issues/138)) ([65ee544](https://github.com/lusu007/dienstplan/commit/65ee544b3d10dcc1a44104325f7db7a8185e9e45))

## [0.4.41](https://github.com/lusu007/dienstplan/compare/v0.4.40...v0.4.41) (2025-07-12)


### Bug Fixes

* Use softprops/action-gh-release@v1 ([#136](https://github.com/lusu007/dienstplan/issues/136)) ([fbfd202](https://github.com/lusu007/dienstplan/commit/fbfd202b6a7713c24859859cbdb12d151394ccc4))

## [0.4.40](https://github.com/lusu007/dienstplan/compare/v0.4.39...v0.4.40) (2025-07-12)


### Bug Fixes

* Install codemagic-cli-tools ([#134](https://github.com/lusu007/dienstplan/issues/134)) ([c909ae7](https://github.com/lusu007/dienstplan/commit/c909ae73c39d88aa54aa329edfe5f33edd1de5c4))

## [0.4.39](https://github.com/lusu007/dienstplan/compare/v0.4.38...v0.4.39) (2025-07-12)


### Bug Fixes

* Add debug output to app-store-connect ([#132](https://github.com/lusu007/dienstplan/issues/132)) ([888bd5d](https://github.com/lusu007/dienstplan/commit/888bd5d2ba7292f95d96ae54c75368f3209b68c5))

## [0.4.38](https://github.com/lusu007/dienstplan/compare/v0.4.37...v0.4.38) (2025-07-12)


### Bug Fixes

* Add debug output to app-store-connect ([#130](https://github.com/lusu007/dienstplan/issues/130)) ([fea5b37](https://github.com/lusu007/dienstplan/commit/fea5b375b692eb05c9bde91c7d246ff66fb45531))

## [0.4.37](https://github.com/lusu007/dienstplan/compare/v0.4.36...v0.4.37) (2025-07-12)


### Bug Fixes

* Use correct env variable for IPA path ([#128](https://github.com/lusu007/dienstplan/issues/128)) ([f5360ac](https://github.com/lusu007/dienstplan/commit/f5360ac39e6bb5279d512bd863ed281f517e3b72))

## [0.4.36](https://github.com/lusu007/dienstplan/compare/v0.4.35...v0.4.36) (2025-07-11)


### Bug Fixes

* Use find to find exported IPA ([#126](https://github.com/lusu007/dienstplan/issues/126)) ([68ab7c5](https://github.com/lusu007/dienstplan/commit/68ab7c5bd68dbf0e3e6777cd2baa533709212115))

## [0.4.35](https://github.com/lusu007/dienstplan/compare/v0.4.34...v0.4.35) (2025-07-11)


### Bug Fixes

* Use echo and plutil to create ExportOptions.plist ([#124](https://github.com/lusu007/dienstplan/issues/124)) ([9928fd7](https://github.com/lusu007/dienstplan/commit/9928fd7af626b8f7edbb0c77cdb3add6edaf5366))

## [0.4.34](https://github.com/lusu007/dienstplan/compare/v0.4.33...v0.4.34) (2025-07-11)


### Bug Fixes

* Use correct path for exportOptionsPlist and fix EOF ([#122](https://github.com/lusu007/dienstplan/issues/122)) ([56171f5](https://github.com/lusu007/dienstplan/commit/56171f5bb4fd78d13ac560f0df537a07554920ad))

## [0.4.33](https://github.com/lusu007/dienstplan/compare/v0.4.32...v0.4.33) (2025-07-11)


### Bug Fixes

* Remove README.md in widgets ([#120](https://github.com/lusu007/dienstplan/issues/120)) ([180054e](https://github.com/lusu007/dienstplan/commit/180054eaa906791b58c61eee0f0ad07e8c52e071))
* update release-please-manifest.json ([d085fe3](https://github.com/lusu007/dienstplan/commit/d085fe370eb98b4ca7b1aed2b223e7f4978da0e2))
* Use correct path for exportOptionsPlist ([#117](https://github.com/lusu007/dienstplan/issues/117)) ([b7047e7](https://github.com/lusu007/dienstplan/commit/b7047e782a7cfffb5d4575eff4bec312ee4cb191))

## [0.4.33](https://github.com/lusu007/dienstplan/compare/v0.4.32...v0.4.33) (2025-07-11)


### Bug Fixes

* Use correct path for exportOptionsPlist ([#117](https://github.com/lusu007/dienstplan/issues/117)) ([b7047e7](https://github.com/lusu007/dienstplan/commit/b7047e782a7cfffb5d4575eff4bec312ee4cb191))

## [0.4.32](https://github.com/lusu007/dienstplan/compare/v0.4.31...v0.4.32) (2025-07-11)


### Bug Fixes

* add signing config to podfile ([#115](https://github.com/lusu007/dienstplan/issues/115)) ([c0979fb](https://github.com/lusu007/dienstplan/commit/c0979fb521dc56df725691f96d8087ef9b483ad3))

## [0.4.31](https://github.com/lusu007/dienstplan/compare/v0.4.30...v0.4.31) (2025-07-11)


### Bug Fixes

* add signing config ([#113](https://github.com/lusu007/dienstplan/issues/113)) ([d34431c](https://github.com/lusu007/dienstplan/commit/d34431c80efdda4f75a620a03599752a8e0d0ebd))

## [0.4.30](https://github.com/lusu007/dienstplan/compare/v0.4.29...v0.4.30) (2025-07-11)


### Bug Fixes

* Use xcodebuild to sign the app ([#111](https://github.com/lusu007/dienstplan/issues/111)) ([f047455](https://github.com/lusu007/dienstplan/commit/f047455a4dd12981fe3937f63f7fa7e622e11da9))

## [0.4.29](https://github.com/lusu007/dienstplan/compare/v0.4.28...v0.4.29) (2025-07-10)


### Bug Fixes

* Use correct flag for base64 on macos ([#109](https://github.com/lusu007/dienstplan/issues/109)) ([6ce51ce](https://github.com/lusu007/dienstplan/commit/6ce51ce00c9687dd11ddc8874e28e1e840df9dd8))

## [0.4.28](https://github.com/lusu007/dienstplan/compare/v0.4.27...v0.4.28) (2025-07-09)


### Bug Fixes

* Rework release workflow ([#107](https://github.com/lusu007/dienstplan/issues/107)) ([39fd0d3](https://github.com/lusu007/dienstplan/commit/39fd0d3fcbb7e5761cd831f7fef485682f13bae8))

## [0.4.27](https://github.com/lusu007/dienstplan/compare/v0.4.26...v0.4.27) (2025-07-09)


### Bug Fixes

* Show certificate details ([#105](https://github.com/lusu007/dienstplan/issues/105)) ([4b72199](https://github.com/lusu007/dienstplan/commit/4b721994260719959fabe5cf5841f1e84e856408))

## [0.4.26](https://github.com/lusu007/dienstplan/compare/v0.4.25...v0.4.26) (2025-07-09)


### Bug Fixes

* Verify certificate ([#103](https://github.com/lusu007/dienstplan/issues/103)) ([5e49db7](https://github.com/lusu007/dienstplan/commit/5e49db79633a406ee85d5f1a51b90a457988d424))

## [0.4.25](https://github.com/lusu007/dienstplan/compare/v0.4.24...v0.4.25) (2025-07-09)


### Bug Fixes

* Improve verification ([#101](https://github.com/lusu007/dienstplan/issues/101)) ([47b61bc](https://github.com/lusu007/dienstplan/commit/47b61bce9113b08b1d4e2c65ce4279d48eb47bb6))

## [0.4.24](https://github.com/lusu007/dienstplan/compare/v0.4.23...v0.4.24) (2025-07-09)


### Bug Fixes

* Sign app after framework ([#99](https://github.com/lusu007/dienstplan/issues/99)) ([1802d74](https://github.com/lusu007/dienstplan/commit/1802d7409c3f995a775be68ceb8598ee23ed7f0b))

## [0.4.23](https://github.com/lusu007/dienstplan/compare/v0.4.22...v0.4.23) (2025-07-09)


### Bug Fixes

* Directly sign Flutter framework ([#97](https://github.com/lusu007/dienstplan/issues/97)) ([0a9ce0d](https://github.com/lusu007/dienstplan/commit/0a9ce0da06ee8b09012ce007cf4876cfc87180b5))

## [0.4.22](https://github.com/lusu007/dienstplan/compare/v0.4.21...v0.4.22) (2025-07-09)


### Bug Fixes

* Sign Flutter framework ([#95](https://github.com/lusu007/dienstplan/issues/95)) ([0167563](https://github.com/lusu007/dienstplan/commit/016756361c00358f47c6121bdca672f00fc9cd81))

## [0.4.21](https://github.com/lusu007/dienstplan/compare/v0.4.20...v0.4.21) (2025-07-09)


### Bug Fixes

* Sign frameworks before signing app ([#93](https://github.com/lusu007/dienstplan/issues/93)) ([7d2fb92](https://github.com/lusu007/dienstplan/commit/7d2fb92c9bb0f691ee1246468419f7757f569329))

## [0.4.20](https://github.com/lusu007/dienstplan/compare/v0.4.19...v0.4.20) (2025-07-09)


### Bug Fixes

* Sign all frameworks ([#91](https://github.com/lusu007/dienstplan/issues/91)) ([cba3231](https://github.com/lusu007/dienstplan/commit/cba32314e5d3427ea00c6d253770455e34b5ed02))

## [0.4.19](https://github.com/lusu007/dienstplan/compare/v0.4.18...v0.4.19) (2025-07-09)


### Bug Fixes

* Embed provisioning profile ([#89](https://github.com/lusu007/dienstplan/issues/89)) ([bfaaf24](https://github.com/lusu007/dienstplan/commit/bfaaf245718bcdb48b785bf5d92c2a42520035a1))

## [0.4.18](https://github.com/lusu007/dienstplan/compare/v0.4.17...v0.4.18) (2025-07-09)


### Bug Fixes

* Use correct certificate name ([#87](https://github.com/lusu007/dienstplan/issues/87)) ([7e69585](https://github.com/lusu007/dienstplan/commit/7e695858a2f060c5bdba705c95a4cee0d24d0aa1))

## [0.4.17](https://github.com/lusu007/dienstplan/compare/v0.4.16...v0.4.17) (2025-07-09)


### Bug Fixes

* Manually sign app ([#85](https://github.com/lusu007/dienstplan/issues/85)) ([cebbc2f](https://github.com/lusu007/dienstplan/commit/cebbc2f79d78a5712ab74a2c3c67b4d4057b5937))

## [0.4.16](https://github.com/lusu007/dienstplan/compare/v0.4.15...v0.4.16) (2025-07-09)


### Bug Fixes

* Use correct keychain for Flutter build ([#83](https://github.com/lusu007/dienstplan/issues/83)) ([37f9460](https://github.com/lusu007/dienstplan/commit/37f9460c4b4bc0b464d233e788df207a590f8edc))

## [0.4.15](https://github.com/lusu007/dienstplan/compare/v0.4.14...v0.4.15) (2025-07-09)


### Bug Fixes

* Use correct Flutter build command ([#81](https://github.com/lusu007/dienstplan/issues/81)) ([f551546](https://github.com/lusu007/dienstplan/commit/f551546c1f1f317e5deb1e1726769278ec1ff444))

## [0.4.14](https://github.com/lusu007/dienstplan/compare/v0.4.13...v0.4.14) (2025-07-09)


### Bug Fixes

* Correct certificate extraction ([#79](https://github.com/lusu007/dienstplan/issues/79)) ([7441a34](https://github.com/lusu007/dienstplan/commit/7441a34785e4c8b52595336fe704f67918e8d4f0))

## [0.4.13](https://github.com/lusu007/dienstplan/compare/v0.4.12...v0.4.13) (2025-07-09)


### Bug Fixes

* Fix provisioning profile decoding ([#77](https://github.com/lusu007/dienstplan/issues/77)) ([38e8f40](https://github.com/lusu007/dienstplan/commit/38e8f4019166be06c270da8cb3e6d1eee2cabcb4))

## [0.4.12](https://github.com/lusu007/dienstplan/compare/v0.4.11...v0.4.12) (2025-07-09)


### Bug Fixes

* Use flutter build with built-in signing ([#73](https://github.com/lusu007/dienstplan/issues/73)) ([be65c7e](https://github.com/lusu007/dienstplan/commit/be65c7e264377c576237fdcd9320cd393c4739a9))

## [0.4.12](https://github.com/lusu007/dienstplan/compare/v0.4.11...v0.4.12) (2025-07-09)


### Bug Fixes

* Use flutter build with built-in signing ([#73](https://github.com/lusu007/dienstplan/issues/73)) ([be65c7e](https://github.com/lusu007/dienstplan/commit/be65c7e264377c576237fdcd9320cd393c4739a9))

## [0.4.11](https://github.com/lusu007/dienstplan/compare/v0.4.10...v0.4.11) (2025-07-09)


### Bug Fixes

* Debug certificate verification ([#71](https://github.com/lusu007/dienstplan/issues/71)) ([9042c32](https://github.com/lusu007/dienstplan/commit/9042c32b5f86ee7b3977369a9561232e2f047adf))

## [0.4.10](https://github.com/lusu007/dienstplan/compare/v0.4.9...v0.4.10) (2025-07-09)


### Bug Fixes

* Add team id to workflow ([#69](https://github.com/lusu007/dienstplan/issues/69)) ([bac3288](https://github.com/lusu007/dienstplan/commit/bac3288ed5c3ee7e3c57cdc02fb9cd32520cbc3b))

## [0.4.9](https://github.com/lusu007/dienstplan/compare/v0.4.8...v0.4.9) (2025-07-09)


### Bug Fixes

* Add application identifier to entitlements ([#67](https://github.com/lusu007/dienstplan/issues/67)) ([342b6ed](https://github.com/lusu007/dienstplan/commit/342b6ed91869f13224dfa5680e4b910e74dc7efa))

## [0.4.8](https://github.com/lusu007/dienstplan/compare/v0.4.7...v0.4.8) (2025-07-09)


### Bug Fixes

* Sign frameworks before signing app ([#65](https://github.com/lusu007/dienstplan/issues/65)) ([cc84836](https://github.com/lusu007/dienstplan/commit/cc84836e44a61a7b556481ce515c0092155f62a4))

## [0.4.7](https://github.com/lusu007/dienstplan/compare/v0.4.6...v0.4.7) (2025-07-09)


### Bug Fixes

* Add mobileprovision file to app ([#63](https://github.com/lusu007/dienstplan/issues/63)) ([37d79c8](https://github.com/lusu007/dienstplan/commit/37d79c8610f89a97e96a96f89d8e8e017c6a9cb6))

## [0.4.6](https://github.com/lusu007/dienstplan/compare/v0.4.5...v0.4.6) (2025-07-09)


### Bug Fixes

* Use correct arguments for app-store-connect publish ([#61](https://github.com/lusu007/dienstplan/issues/61)) ([60e6836](https://github.com/lusu007/dienstplan/commit/60e6836b0343b33f5df2bb45e3c45ad9a9fa8a95))

## [0.4.5](https://github.com/lusu007/dienstplan/compare/v0.4.4...v0.4.5) (2025-07-08)


### Bug Fixes

* Install codemagic cli with --break-system-packages ([#59](https://github.com/lusu007/dienstplan/issues/59)) ([3467fae](https://github.com/lusu007/dienstplan/commit/3467fae1cb9a2faab471290ad6b6410fe974446e))

## [0.4.4](https://github.com/lusu007/dienstplan/compare/v0.4.3...v0.4.4) (2025-07-08)


### Bug Fixes

* Change bundle id to io.scelus.dienstplan ([#56](https://github.com/lusu007/dienstplan/issues/56)) ([b549d2b](https://github.com/lusu007/dienstplan/commit/b549d2b3819b47a670b526041379f9e0d1106769))
* Rework codemagic cli installation ([#58](https://github.com/lusu007/dienstplan/issues/58)) ([6724325](https://github.com/lusu007/dienstplan/commit/672432513ad46f842ff976f71f3d66d69eb5ff56))

## [0.4.3](https://github.com/lusu007/dienstplan/compare/v0.4.2...v0.4.3) (2025-07-08)


### Bug Fixes

* Remove ios flavors ([#54](https://github.com/lusu007/dienstplan/issues/54)) ([6a5eefc](https://github.com/lusu007/dienstplan/commit/6a5eefc83ba381731f136ba5ca496a559eb829be))

## [0.4.2](https://github.com/lusu007/dienstplan/compare/v0.4.1...v0.4.2) (2025-07-08)


### Bug Fixes

* Install codemagic cli via pip ([#51](https://github.com/lusu007/dienstplan/issues/51)) ([2287c8b](https://github.com/lusu007/dienstplan/commit/2287c8b18c2056dd4221395c14a79e910046648b))

## [0.4.1](https://github.com/lusu007/dienstplan/compare/v0.4.0...v0.4.1) (2025-07-08)


### Bug Fixes

* Add debug messages to ios release pipeline ([#49](https://github.com/lusu007/dienstplan/issues/49)) ([350da40](https://github.com/lusu007/dienstplan/commit/350da40420ca24e2ebaebda763773cd241756572))

## [0.4.0](https://github.com/lusu007/dienstplan/compare/v0.3.1...v0.4.0) (2025-07-08)


### Features

* Add ios release pipeline ([#46](https://github.com/lusu007/dienstplan/issues/46)) ([7dedf5a](https://github.com/lusu007/dienstplan/commit/7dedf5a097ec1b72443c9d6d6450eeae2f9fd4ac))

## [0.3.1](https://github.com/lusu007/dienstplan/compare/v0.3.0...v0.3.1) (2025-07-07)


### Bug Fixes

* Use correct build output directory ([#44](https://github.com/lusu007/dienstplan/issues/44)) ([e5a355a](https://github.com/lusu007/dienstplan/commit/e5a355a81e73d89b165669e93d900a8d66f8699a))

## [0.3.0](https://github.com/lusu007/dienstplan/compare/v0.2.0...v0.3.0) (2025-07-07)


### Features

* Add dynamic icon mapping for duty schedules ([#37](https://github.com/lusu007/dienstplan/issues/37)) ([642aed4](https://github.com/lusu007/dienstplan/commit/642aed4677d403338079585eecb75e562f21068f))
* Add horizontal swipe gesture to switch between days ([#43](https://github.com/lusu007/dienstplan/issues/43)) ([b5b4f12](https://github.com/lusu007/dienstplan/commit/b5b4f12671c827a75c135fe6421985bee56ba5d6))
* Add landscape design ([#33](https://github.com/lusu007/dienstplan/issues/33)) ([954c721](https://github.com/lusu007/dienstplan/commit/954c72183e639f20c400250196683f1e75875fdf))
* Configure app flavors ([#41](https://github.com/lusu007/dienstplan/issues/41)) ([c34223e](https://github.com/lusu007/dienstplan/commit/c34223ec23b799e5b21189ff3bdb00bb6a89dfe5))
* redesign calendar screen and update schedule data ([#40](https://github.com/lusu007/dienstplan/issues/40)) ([b535873](https://github.com/lusu007/dienstplan/commit/b5358739b0376d11fe7b76b18ec1c3a69ef583ce))
* Rework README and CONTRIBUTING.md ([#36](https://github.com/lusu007/dienstplan/issues/36)) ([82e743d](https://github.com/lusu007/dienstplan/commit/82e743d9c7e7795e11506e6e9073f3055a971f3f))


### Bug Fixes

* Fix size of selection cards ([#38](https://github.com/lusu007/dienstplan/issues/38)) ([0e19ccd](https://github.com/lusu007/dienstplan/commit/0e19ccd476d4cd7a43bfa4bd345cab365d093fd3))
* Rename APK and AAB files to include version and build number ([#35](https://github.com/lusu007/dienstplan/issues/35)) ([9f0f236](https://github.com/lusu007/dienstplan/commit/9f0f236ae4fd2eed34f6f54ecb64c18b793593dc))
* Reset preferred duty group when switching duty schedule ([#42](https://github.com/lusu007/dienstplan/issues/42)) ([03d68f2](https://github.com/lusu007/dienstplan/commit/03d68f2fef3a8989da281f6dbba71d8611b382fd))
* Setup process can now be interrupted with app restarts ([#39](https://github.com/lusu007/dienstplan/issues/39)) ([2ce74c6](https://github.com/lusu007/dienstplan/commit/2ce74c64ec317d8411c1cc638cee02ee599cdead))

## [0.2.0](https://github.com/lusu007/dienstplan/compare/v0.1.0...v0.2.0) (2025-07-05)


### Features

* Add a preferred duty group system ([#20](https://github.com/lusu007/dienstplan/issues/20)) ([3b66b08](https://github.com/lusu007/dienstplan/commit/3b66b08d2aaf53aec13a71c7dfcf3f3195d032d7))
* Add about dialog ([#11](https://github.com/lusu007/dienstplan/issues/11)) ([ad080a3](https://github.com/lusu007/dienstplan/commit/ad080a305fa404d1be2d99b4ab77941ea8178023))
* Add disclaimer to about screen ([#21](https://github.com/lusu007/dienstplan/issues/21)) ([936c37b](https://github.com/lusu007/dienstplan/commit/936c37bdfd4cb2a16b806b1055d3ed5b89244f10))
* Implement database indexes ([#16](https://github.com/lusu007/dienstplan/issues/16)) ([c29214d](https://github.com/lusu007/dienstplan/commit/c29214d4900d51b6b1bb935eafa3b625f922b23f))
* Improve settings screen design and spacing ([#23](https://github.com/lusu007/dienstplan/issues/23)) ([96be883](https://github.com/lusu007/dienstplan/commit/96be88384087daafa2eb6296082f6d998e81d2ac))
* Make is possible to select no preferred duty group ([#25](https://github.com/lusu007/dienstplan/issues/25)) ([6cd4591](https://github.com/lusu007/dienstplan/commit/6cd4591d6ea13982114040c1a7642731776dec61))
* Make it possible to define duty order in schedules schema ([#31](https://github.com/lusu007/dienstplan/issues/31)) ([c5136e6](https://github.com/lusu007/dienstplan/commit/c5136e6fca1c9258a11bfce6f6fffaa385dd64ac))
* Redesign first time setup screen ([#13](https://github.com/lusu007/dienstplan/issues/13)) ([2a1191d](https://github.com/lusu007/dienstplan/commit/2a1191d79ba48038df11dd5ae7b9eece14349ebf))
* Redesign the dialogs on settings screen ([#27](https://github.com/lusu007/dienstplan/issues/27)) ([4ca60d3](https://github.com/lusu007/dienstplan/commit/4ca60d33cffd68bfd3336c48267a689cf5185c61))
* Restructure settings screen ([#22](https://github.com/lusu007/dienstplan/issues/22)) ([b468710](https://github.com/lusu007/dienstplan/commit/b468710704269e2ccbf66919b0629b15c03ed5ef))
* Show duties of preferred duty group in calendar ([#24](https://github.com/lusu007/dienstplan/issues/24)) ([5dea194](https://github.com/lusu007/dienstplan/commit/5dea194788fe62d0a2f2c0b0f4023952fef7dc92))


### Bug Fixes

* Continue button is disabled when generating schedules ([#18](https://github.com/lusu007/dienstplan/issues/18)) ([f0cd924](https://github.com/lusu007/dienstplan/commit/f0cd924dadfd8c65b3ad6d9914f58e5d989d8d43))
* Correctly save and load preferred duty group on app restarts ([#30](https://github.com/lusu007/dienstplan/issues/30)) ([9a3748a](https://github.com/lusu007/dienstplan/commit/9a3748a65710dca3cf5d1be4fa2ab117e48352b5))
* Do not load default config when first setup is not completed ([#17](https://github.com/lusu007/dienstplan/issues/17)) ([d30fe2a](https://github.com/lusu007/dienstplan/commit/d30fe2a80db46108d8a2ad3ee30b8bdd192039ba))
* Dont show back button on calendar screen ([#19](https://github.com/lusu007/dienstplan/issues/19)) ([f0d33bc](https://github.com/lusu007/dienstplan/commit/f0d33bcd03cb786cc4a43f72f09b5e85dfa89c03))
* Duties are offset by one day ([#14](https://github.com/lusu007/dienstplan/issues/14)) ([7e98991](https://github.com/lusu007/dienstplan/commit/7e989910c4c069e54b9af3adf4d47464b748e6ce))
* Load duties after restart ([#15](https://github.com/lusu007/dienstplan/issues/15)) ([94dda7f](https://github.com/lusu007/dienstplan/commit/94dda7f46b827ef5d1a22c612471429454df6041))
* Make components more resuable ([#28](https://github.com/lusu007/dienstplan/issues/28)) ([1e32fcc](https://github.com/lusu007/dienstplan/commit/1e32fcc118de541672e1cd2a97b652f4c41bf6c4))
* Make disclaimer more precise ([#32](https://github.com/lusu007/dienstplan/issues/32)) ([b440eae](https://github.com/lusu007/dienstplan/commit/b440eaecd083ef1e2b4ab80a4644e3027f1de9d4))
* Reorder general settings ([#26](https://github.com/lusu007/dienstplan/issues/26)) ([06f441f](https://github.com/lusu007/dienstplan/commit/06f441fe5d6dd41697a65b68f1694193c197398c))

## [0.1.0](https://github.com/lusu007/dienstplan/compare/v0.0.2...v0.1.0) (2025-06-17)


### Features

* Loading circle on generation ([#8](https://github.com/lusu007/dienstplan/issues/8)) ([4538128](https://github.com/lusu007/dienstplan/commit/4538128b57f0c9abd6de2e72faf61e4dc711fc8e))

## [0.0.2](https://github.com/lusu007/dienstplan/compare/v0.0.1...v0.0.2) (2025-06-17)


### Features

* Add App logo and splash screen ([5ad9b89](https://github.com/lusu007/dienstplan/commit/5ad9b898f38ad3986aee1d0effe7d9c215cb092a))
* add batch saving of schedules ([fe3918d](https://github.com/lusu007/dienstplan/commit/fe3918d67d64024b0da60268020b0f7a894373de))
* Add code signing and release workflow ([2c253b0](https://github.com/lusu007/dienstplan/commit/2c253b01d3da37ca486faf3f810f73c7ee7497a7))
* add license page ([2c6f1ea](https://github.com/lusu007/dienstplan/commit/2c6f1ea0548df33cce2aec760d3373685061e10e))
* Add localization for calendar header and discrete back to today button ([067e9a5](https://github.com/lusu007/dienstplan/commit/067e9a50f6e1f8d33311ddb48491874cd49b335f))
* Generate schedules for 2018 to 2100 ([e0558e6](https://github.com/lusu007/dienstplan/commit/e0558e63009f1ff8484ae23eda56077c1c894bff))
* Initial commit ([885da18](https://github.com/lusu007/dienstplan/commit/885da1837a2d717eaa1924e75c717b21d7655289))
* Update app icon ([e2db901](https://github.com/lusu007/dienstplan/commit/e2db9016cd03c9a12725ce655ce91a3c8c6ccea6))
* Update design of the duty list ([4a8b205](https://github.com/lusu007/dienstplan/commit/4a8b2051863106179dc532023ae551c1091f543d))
* Update README.md ([02ae7ba](https://github.com/lusu007/dienstplan/commit/02ae7ba8c3f9085f18a725962fe96857fcdd6a9b))


### Bug Fixes

* Adapt generation and caching to show duties in all days ([7165bb2](https://github.com/lusu007/dienstplan/commit/7165bb2ccd1cf3e0fb44dc8700386b9afcc021c1))
* Add missing metdata to translations ([9f0ca3c](https://github.com/lusu007/dienstplan/commit/9f0ca3cafa10d079d1c9b33c88d2e98717b14d49))
* Correctly load schedules and duties on startup ([9d2e526](https://github.com/lusu007/dienstplan/commit/9d2e5264b142e928c10f90c7a49105fcfaea3423))
* Data reset now correctly resets all data and starts basic setup again ([0dca8b9](https://github.com/lusu007/dienstplan/commit/0dca8b9b32cc7a1562cbc9d8e1dcf6b3dcab4d2b))
* Dont use relative imports ([e1101bb](https://github.com/lusu007/dienstplan/commit/e1101bb2844262abd5729dd6e570e763edbfbb23))
* fix linting errors ([e202fd2](https://github.com/lusu007/dienstplan/commit/e202fd29db0ca442584b1810ff82d8db391e15fe))
* Fix linting errors ([992b00c](https://github.com/lusu007/dienstplan/commit/992b00c8f0c136af409b2414b45ed15d4413d197))
* fix schedule generation in the past ([d673793](https://github.com/lusu007/dienstplan/commit/d67379393130781d0a20128e486de471b3a1e85c))
* Implement selective generation of schedules ([2aefc85](https://github.com/lusu007/dienstplan/commit/2aefc85f2d8327fcc5be76173e0882690803d90f))
* Improve design of settings screen ([f82b93e](https://github.com/lusu007/dienstplan/commit/f82b93e38c85696c41a28be486ba3807681a5f98))
* Optimize caching and loading of schedules ([9966c82](https://github.com/lusu007/dienstplan/commit/9966c829ec7b8b87c35822242e7b92cb0edfa0e3))
* Prepare App for release on Google Play ([f2c8ea7](https://github.com/lusu007/dienstplan/commit/f2c8ea7ecdac6acda277289c2ced93602b1e591c))
* Remove background from logo ([c51abbe](https://github.com/lusu007/dienstplan/commit/c51abbe8d02a8d094a9ef2fa437941bfe3d5edb6))
* Remove tests to add them back later ([29445d5](https://github.com/lusu007/dienstplan/commit/29445d58237a9d89bf0bade206420b6bd28a43b3))
* Remove unused permission from AndroidManifest ([340800d](https://github.com/lusu007/dienstplan/commit/340800d3f5de37bfc0edf2e800efd506544aca39))
* Remove web folder ([75e8e72](https://github.com/lusu007/dienstplan/commit/75e8e72c41a70a04fcba5840695f53780020d69e))


### Miscellaneous Chores

* Add missing permissions to release-please workflow ([38d3084](https://github.com/lusu007/dienstplan/commit/38d30847e19e373e5caa10c149601bf976aa38a8))
* Change release-please config ([c586a0c](https://github.com/lusu007/dienstplan/commit/c586a0c97c26f55a7502aaacb0cec664211e76ce))
* Release please 0.0.1 ([cd3209c](https://github.com/lusu007/dienstplan/commit/cd3209ce8c94c6fb5dc6700c0e66accc4deef8da))
* update release-please-config.json ([8a40a75](https://github.com/lusu007/dienstplan/commit/8a40a7524090be57fb0a217ff9cdf7899cc423ad))
