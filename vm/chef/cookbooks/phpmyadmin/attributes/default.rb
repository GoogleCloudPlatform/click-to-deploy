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
default['phpmyadmin']['twig']['version'] = '3.31.1'
