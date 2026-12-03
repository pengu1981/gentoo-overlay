# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="OpenVINO Execution Provider plugin for ONNX Runtime"
HOMEPAGE="https://github.com"
SRC_URI="https://github.com/onnxruntime/onnxruntime-ep-openvino/archive/refs/tags/v${PV}.zip -> ${P}.zip"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"




DEPEND="
	>=sci-libs/onnxruntime-1.23.0:=
	>=sci-libs/openvino-2024.4.0:=
	dev-cpp/ms-gsl
	dev-cpp/nlohmann_json

"
RDEPEND="${DEPEND}"


src_prepare() {
	cmake_src_prepare

	sed -i 's/find_package(OpenVINO 2026.4/find_package(OpenVINO 2026.3/' cmake/openvino.cmake || die
	sed -i 's/OpenVINOVersion(2026, 4)/OpenVINOVersion(2026, 3)/' plugin/ov_version.h || die
	sed -i '/cpu_va_access/d' plugin/ov_shared_context.cc || die
	sed -i 's/Ort::Experimental::EpContextConfig/Ort::EpContextConfig/g' plugin/*.cc plugin/*.h || die
	sed -i 's/\bnlohmann_json\b/nlohmann_json::nlohmann_json/g' plugin/CMakeLists.txt || die
	sed -i 's/-Werror//g' CMakeLists.txt plugin/CMakeLists.txt || die
	sed -i '/add_subdirectory(tests)/d' CMakeLists.txt || die
	sed -i '/add_subdirectory(tools)/d' CMakeLists.txt || die

	cat <<- 'EOF' > cmake/deps.cmake || die
		find_package(Microsoft.GSL REQUIRED)
		find_package(nlohmann_json REQUIRED)
	EOF
}








src_configure() {
	local ov_cmake_dir
	ov_cmake_dir="$(dirname "$(find "${ESYSROOT}/usr/$(get_libdir)/cmake" -iname "OpenVINOConfig.cmake" | head -n 1)")"

	local mycmakeargs=(
		-DCMAKE_PREFIX_PATH="${ESYSROOT}/usr/$(get_libdir)/cmake/onnxruntime"
		-DOpenVINO_DIR="${ov_cmake_dir}"
		-DCMAKE_SKIP_RPATH=ON	
		-Wno-dev
	)

	ONNXRUNTIME_ROOT_DIR="${ESYSROOT}/usr" \
	INTEL_OPENVINO_DIR="${ESYSROOT}/usr" \
	cmake_src_configure
}



src_install() {
	dolib.so "${BUILD_DIR}"/plugin/libonnxruntime_providers_openvino_plugin.so*
}



