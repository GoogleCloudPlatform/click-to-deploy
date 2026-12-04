# Copyright 2024 Google LLC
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

default['mautic']['packages'] = [
    'libicu-dev',
    'libxmlrpc-epi0',
    'libxslt1.1',
    'libzip4',
    'unzip',
    'php8.3-bcmath',
    'php8.3-gmp',
    'php8.3-imap',
]

default['mautic']['version'] = '6.0.10'
default['mautic']['sha256'] = '40dc77dc2a7daca2e320f9b27533037e664ffcb19ad9583005f2e13438719a80'
default['mautic']['composer']['version'] = '2.11.3'
default['mautic']['composer']['sha256'] = '04f8b003da4e3a2459056591fbfebd02b4dc3e5adeb158616b90cf55a65113ec'
# Exact versions pinned for targeted CVE remediation on top of the official
# Mautic 6.0.10 lockfile so all other bundled runtime packages stay locked:
# - mtdowling/jmespath.php 2.11.0 (CVE-2026-54133, fixed >= 2.9.1)
default['mautic']['composer_pins'] = {
  'mtdowling/jmespath.php' => '2.11.0'
}
default['mautic']['user'] = 'www-data'
default['mautic']['db']['name'] = 'mautic'

default['php83']['distribution'] = 'bookworm'
default['mysql']['apt']['file'] = 'mysql-apt-config_0.8.36-1_all.deb'
default['mysql']['apt']['md5'] = '9698a5d5980c16b79673318330607993'
default['mysql']['apt']['url'] = 'https://repo.mysql.com/mysql-apt-config_0.8.36-1_all.deb'
