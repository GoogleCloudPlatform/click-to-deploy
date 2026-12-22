# Copyright 2020 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

default['phpmyadmin']['packages'] = ['unzip']
default['phpmyadmin']['version'] = '5.2.3'
default['phpmyadmin']['sha256'] = '2d2e13c735366d318425c78e4ee2cc8fc648d77faba3ddea2cd516e43885733f'
default['phpmyadmin']['composer']['version'] = '2.11.3'
default['phpmyadmin']['composer']['sha256'] = '04f8b003da4e3a2459056591fbfebd02b4dc3e5adeb158616b90cf55a65113ec'
# Narrow version constraints for targeted CVE remediation on top of the
# official phpMyAdmin 5.2.3 lockfile so the remaining bundled runtime packages
# stay locked while allowing compatible patch security releases without
# tripping Composer's advisory blocking policy:
# - twig/twig ^3.32.1 (CVE-2026-46633 >= 3.26.0; CVE-2026-156285..156288 >= 3.32.1)
# - symfony/filesystem ~5.4.56 (CVE-2026-135803, fixed >= 5.4.56)
# - symfony/expression-language ~5.4.59 (CVE-2026-109449, CVE-2026-149633)
# - symfony/cache ~5.4.59 (CVE-2026-45073, CVE-2026-149635, CVE-2026-149637)
# - symfony/config ~5.4.56 (CVE-2026-123824, fixed >= 5.4.56)
# - symfony/process ~5.4.54 (CVE-2026-24739 >= 5.4.51; CVE-2024-51736 >= 5.4.46)
# - paragonie/sodium_compat ^1.25.1 (CVE-2025-69277, fixed >= 1.24.0)
default['phpmyadmin']['composer_pins'] = {
  'twig/twig' => '^3.32.1',
  'symfony/cache' => '~5.4.59',
  'symfony/config' => '~5.4.56',
  'symfony/expression-language' => '~5.4.59',
  'symfony/filesystem' => '~5.4.56',
  'symfony/process' => '~5.4.54',
  'paragonie/sodium_compat' => '^1.25.1'
}
