# Changelog

## [2.0.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.13.0...klods-ruby/v2.0.0) (2027-01-02)


### ⚠ BREAKING CHANGES

* With an href, list_item now puts attributes such as id and data on the link instead of the <li>. Only the class stays on the <li>. Ids made from labels with letters outside a-z are different too, such as klods-field-café instead of klods-field-caf.

### Features

* Let everything work without inline JavaScript ([#48](https://github.com/druewilding/klods-ruby/issues/48)) ([8293fc3](https://github.com/druewilding/klods-ruby/commit/8293fc3a5fdc724da8670e0215bc7025dfcba685))


### Bug Fixes

* Keep what a one-line block returns in Rails views ([#44](https://github.com/druewilding/klods-ruby/issues/44)) ([408f932](https://github.com/druewilding/klods-ruby/commit/408f9322bbed81972246838a8dd391b93d477d84))
* Leave out a chart's legend when no series has a label ([#46](https://github.com/druewilding/klods-ruby/issues/46)) ([4e19ddc](https://github.com/druewilding/klods-ruby/commit/4e19ddce935f088081d33a2a1543c93af166e49f))
* Make list item links, forms, alerts, raw and tooltips work properly in Rails ([#47](https://github.com/druewilding/klods-ruby/issues/47)) ([06345f1](https://github.com/druewilding/klods-ruby/commit/06345f12682af19c086be8a548e8454fe48975bd))
* Send a value of true or false from buttons, options and checkboxes ([#45](https://github.com/druewilding/klods-ruby/issues/45)) ([1244b3a](https://github.com/druewilding/klods-ruby/commit/1244b3a4d0b67822edc1471ff862d544442d282e))

## [1.13.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.12.0...klods-ruby/v1.13.0) (2027-01-01)


### Features

* Add charts, chat bubbles and everything else new in klods-js 4.6 ([#42](https://github.com/druewilding/klods-ruby/issues/42)) ([3750d0f](https://github.com/druewilding/klods-ruby/commit/3750d0f1a75b95fbb127fffe514029ca12fe30ef))

## [1.12.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.11.0...klods-ruby/v1.12.0) (2026-12-29)


### Features

* Add outline and truncated badges ([#40](https://github.com/druewilding/klods-ruby/issues/40)) ([784921c](https://github.com/druewilding/klods-ruby/commit/784921ca8a6e03d96ff746b1af7d2193938abaa2))

## [1.11.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.10.0...klods-ruby/v1.11.0) (2026-12-19)


### Features

* Add the progress, eyebrow, step list and clickable card builders, and button sizes and ghost danger ([#37](https://github.com/druewilding/klods-ruby/issues/37)) ([6ae22bc](https://github.com/druewilding/klods-ruby/commit/6ae22bcaaf697b3ce803b4f6bcea5f85b15181fd))

## [1.10.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.9.0...klods-ruby/v1.10.0) (2026-12-19)


### Features

* Add the spinner, menu, toolbar, input stack and status bar builders, and six icons ([#35](https://github.com/druewilding/klods-ruby/issues/35)) ([4a28099](https://github.com/druewilding/klods-ruby/commit/4a28099ef29877c15cbccaa588826510ff81b28e))

## [1.9.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.8.0...klods-ruby/v1.9.0) (2026-11-21)


### Features

* Add a segmented control builder: radio buttons drawn as one pill ([#32](https://github.com/druewilding/klods-ruby/issues/32)) ([dae9400](https://github.com/druewilding/klods-ruby/commit/dae940024e2c4c86c02dc5691752e6c4d9e49c09))

## [1.8.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.7.0...klods-ruby/v1.8.0) (2026-11-21)


### Features

* Add the status builder ([#28](https://github.com/druewilding/klods-ruby/issues/28)) ([cac7232](https://github.com/druewilding/klods-ruby/commit/cac7232eac8c984be47dd6ed9868719c57cd3450))

## [1.7.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.6.0...klods-ruby/v1.7.0) (2026-06-29)


### Features

* Make color input fields have editable hex codes ([#25](https://github.com/druewilding/klods-ruby/issues/25)) ([95da86b](https://github.com/druewilding/klods-ruby/commit/95da86b467cdb0ddce978f56b5d0b50220481f0d))

## [1.6.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.5.1...klods-ruby/v1.6.0) (2026-06-28)


### Features

* Enable active property on toc links ([#23](https://github.com/druewilding/klods-ruby/issues/23)) ([130680b](https://github.com/druewilding/klods-ruby/commit/130680be51c85cf7b719dc0bb7eed2c62b103f3f))

## [1.5.1](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.5.0...klods-ruby/v1.5.1) (2026-06-28)


### Bug Fixes

* Support data-* and aria-* nested hash attributes ([#21](https://github.com/druewilding/klods-ruby/issues/21)) ([2237799](https://github.com/druewilding/klods-ruby/commit/2237799d2659292e4e2b618d0a5c009899cfafb4))

## [1.5.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.4.0...klods-ruby/v1.5.0) (2026-06-28)


### Features

* Add link component with plain modifier ([#19](https://github.com/druewilding/klods-ruby/issues/19)) ([c5242c5](https://github.com/druewilding/klods-ruby/commit/c5242c59e1ce66e9295e19cbc032dbc93b795e07))

## [1.4.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.3.1...klods-ruby/v1.4.0) (2026-06-28)


### Features

* Enable narrow stack ([#17](https://github.com/druewilding/klods-ruby/issues/17)) ([6da06b8](https://github.com/druewilding/klods-ruby/commit/6da06b80c76202d6356855d92a730e4ca186dc60))

## [1.3.1](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.3.0...klods-ruby/v1.3.1) (2026-06-28)


### Bug Fixes

* Add proper klods_textarea and klods_select methods ([#15](https://github.com/druewilding/klods-ruby/issues/15)) ([816bd09](https://github.com/druewilding/klods-ruby/commit/816bd09b8270645990b632f623907fcf5a306ee4))
* Wire up textarea and select through Klods::FormBuilder ([#13](https://github.com/druewilding/klods-ruby/issues/13)) ([3195645](https://github.com/druewilding/klods-ruby/commit/31956455c490daa26f144fe177eb1de09c0b29a2))

## [1.3.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.2.0...klods-ruby/v1.3.0) (2026-06-28)


### Features

* Add a Klods::FormBuilder and useful shortcuts for use with Rails ([#10](https://github.com/druewilding/klods-ruby/issues/10)) ([6350be4](https://github.com/druewilding/klods-ruby/commit/6350be42df0333dae7f41cbe7732b7d0deec83c1))

## [1.2.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.1.0...klods-ruby/v1.2.0) (2026-06-27)


### Features

* Accept children as block ([#7](https://github.com/druewilding/klods-ruby/issues/7)) ([06919c6](https://github.com/druewilding/klods-ruby/commit/06919c64ea83a83fb08779ca960dfadf1a19fada))

## [1.1.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v1.0.0...klods-ruby/v1.1.0) (2026-06-27)


### Features

* Implement button with href ([#5](https://github.com/druewilding/klods-ruby/issues/5)) ([afc15f4](https://github.com/druewilding/klods-ruby/commit/afc15f45ef5c35d9e097463540aa6e5ba1e53864))

## [1.0.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v0.2.1...klods-ruby/v1.0.0) (2026-06-27)


### ⚠ BREAKING CHANGES

* Modals are done in a different way now. Please see the documentation.

### Features

* Use the new signature for modals and make tabs and tooltips and toast work ([#3](https://github.com/druewilding/klods-ruby/issues/3)) ([107e88d](https://github.com/druewilding/klods-ruby/commit/107e88d82b5b1bd7267140f0b3b481de393ad24d))

## [0.2.1](https://github.com/druewilding/klods-ruby/compare/klods-ruby/v0.2.0...klods-ruby/v0.2.1) (2026-06-27)


### Bug Fixes

* add lib/klods-ruby.rb so gem auto-require works without require: "klods" ([9e9ebf7](https://github.com/druewilding/klods-ruby/commit/9e9ebf7b81b259b941f85d6602f310bf692911e8))

## [0.2.0](https://github.com/druewilding/klods-ruby/compare/klods-ruby-v0.1.0...klods-ruby/v0.2.0) (2026-06-27)


### Features

* Implement klods-ruby - a Ruby port of klods-js ([d38dfb5](https://github.com/druewilding/klods-ruby/commit/d38dfb55ab55352054d165ded5b68c3266a8a3b6))
