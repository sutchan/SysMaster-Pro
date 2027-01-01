//! crates/sm-ui/src/icons.rs v1.8.225 — 应用图标（自内嵌 ICO 解码 32bpp DIB，供窗口 / 托盘共用）
//!
//! 复用仓库既有 `src-tauri/icons/app.ico`，不引入图像解码依赖：直接解析 ICO 目录，
//! 选取 32bpp BI_RGB 的 DIB 条目（首选 32×32，回退最大尺寸），把自底向上的 BGRA
//! 像素转换为顶行在前的 RGBA。图标损坏 / 无 32bpp 条目时返回 `None`（调用方如实处理）。

/// 内嵌的应用图标（与过渡宿主 `src-tauri` 共用同一份资产）。
const APP_ICO: &[u8] = include_bytes!(concat!(
    env!("CARGO_MANIFEST_DIR"),
    "/../../src-tauri/icons/app.ico"
));

/// RGBA 图标：像素（顶行在前）、宽、高。
pub(crate) type RgbaIcon = (Vec<u8>, u32, u32);

/// 应用图标的 RGBA 像素（供托盘图标使用）。
pub(crate) fn app_icon_rgba() -> Option<RgbaIcon> {
    decode_ico_32bpp(APP_ICO)
}

/// Iced 窗口图标（供 `window::Settings::icon` 使用）；解码或校验失败返回 `None`。
pub(crate) fn window_icon() -> Option<iced::window::Icon> {
    let (rgba, width, height) = app_icon_rgba()?;
    iced::window::icon::from_rgba(rgba, width, height).ok()
}

/// 解析 ICO：选定 32bpp `BI_RGB` 的 DIB 条目并转为 RGBA。
fn decode_ico_32bpp(data: &[u8]) -> Option<RgbaIcon> {
    if data.len() < 6 {
        return None;
    }
    let count = u16::from_le_bytes([data[4], data[5]]) as usize;
    let mut chosen: Option<(u32, u32, usize)> = None;

    for i in 0..count {
        let entry = 6 + i * 16;
        if entry + 16 > data.len() {
            return None;
        }
        let width = if data[entry] == 0 {
            256
        } else {
            data[entry] as u32
        };
        let height = if data[entry + 1] == 0 {
            256
        } else {
            data[entry + 1] as u32
        };
        let offset = read_u32(data, entry + 12)? as usize;
        if offset + 40 > data.len() {
            continue;
        }
        let bi_width = i32::from_le_bytes(data[offset + 4..offset + 8].try_into().ok()?);
        let bi_height = i32::from_le_bytes(data[offset + 8..offset + 12].try_into().ok()?);
        let bpp = u16::from_le_bytes([data[offset + 14], data[offset + 15]]);
        let compression = read_u32(data, offset + 16)?;
        // 仅接受未压缩 32bpp 的 DIB（biHeight 为 XOR + AND 两份位图的总高）。
        if bpp != 32
            || compression != 0
            || bi_width <= 0
            || bi_height != bi_width * 2
            || bi_width as u32 != width
            || (bi_height / 2) as u32 != height
        {
            continue;
        }
        let better = match chosen {
            None => true,
            Some((current, _, _)) => {
                (width == 32 && current != 32) || (width != 32 && current != 32 && width > current)
            }
        };
        if better {
            chosen = Some((width, height, offset));
        }
    }

    let (width, height, offset) = chosen?;
    let pixel_bytes = (width * height * 4) as usize;
    let pixel_start = offset + 40;
    if pixel_start + pixel_bytes > data.len() {
        return None;
    }
    let mut rgba = Vec::with_capacity(pixel_bytes);
    // DIB 行自底向上、每像素 BGRA；输出顶行在前的 RGBA。
    for row in (0..height).rev() {
        let base = pixel_start + (row * width * 4) as usize;
        for x in 0..width {
            let at = base + (x * 4) as usize;
            let pixel = data.get(at..at + 4)?;
            rgba.extend_from_slice(&[pixel[2], pixel[1], pixel[0], pixel[3]]);
        }
    }
    Some((rgba, width, height))
}

fn read_u32(data: &[u8], at: usize) -> Option<u32> {
    let bytes: [u8; 4] = data.get(at..at + 4)?.try_into().ok()?;
    Some(u32::from_le_bytes(bytes))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn embedded_ico_decodes_32x32_rgba_with_alpha() {
        let (rgba, width, height) = decode_ico_32bpp(APP_ICO).expect("内嵌图标应可解码");
        assert_eq!((width, height), (32, 32));
        assert_eq!(rgba.len(), (width * height * 4) as usize);
        let pixels = rgba.as_chunks::<4>().0;
        assert!(pixels.iter().any(|p| p[3] > 0), "应含不透明像素");
        assert!(pixels.iter().any(|p| p[3] == 0), "应含透明像素");
    }

    #[test]
    fn synthetic_ico_flips_rows_and_swaps_bgr_to_rgb() {
        // 2×2、32bpp：DIB 行自底向上；第 0 行（底行）为蓝 / 绿，第 1 行（顶行）为红 / 白。
        let mut data = Vec::new();
        data.extend_from_slice(&[0, 0, 1, 0]); // ICONDIR: reserved, type=1
        data.extend_from_slice(&[1, 0]); // count=1
        data.extend_from_slice(&[2, 2, 0, 0]); // width=2, height=2, colors, reserved
        data.extend_from_slice(&[1, 0]); // planes
        data.extend_from_slice(&[32, 0]); // bitcount（目录项仅作展示，解码以 DIB 头为准）
        let image_size = 40 + 16;
        data.extend_from_slice(&(image_size as u32).to_le_bytes());
        data.extend_from_slice(&22u32.to_le_bytes()); // offset
                                                      // BITMAPINFOHEADER
        data.extend_from_slice(&40u32.to_le_bytes());
        data.extend_from_slice(&2i32.to_le_bytes());
        data.extend_from_slice(&4i32.to_le_bytes()); // 2× (XOR + AND)
        data.extend_from_slice(&1u16.to_le_bytes());
        data.extend_from_slice(&32u16.to_le_bytes());
        data.extend_from_slice(&0u32.to_le_bytes());
        data.extend_from_slice(&16u32.to_le_bytes());
        data.extend_from_slice(&[0; 16]);
        // 像素（BGRA）：底行蓝 (255,0,0)、绿 (0,255,0)；顶行红 (0,0,255)、白 (255,255,255)
        data.extend_from_slice(&[255, 0, 0, 255, 0, 255, 0, 255]);
        data.extend_from_slice(&[0, 0, 255, 255, 255, 255, 255, 255]);
        // AND 掩码（2 行 × 4 字节对齐；内容不参与 RGBA 解码）
        data.extend_from_slice(&[0; 8]);

        let (rgba, w, h) = decode_ico_32bpp(&data).expect("合成 ICO 应可解码");
        assert_eq!((w, h), (2, 2));
        assert_eq!(&rgba[0..4], &[255, 0, 0, 255], "顶行左 = 红");
        assert_eq!(&rgba[4..8], &[255, 255, 255, 255], "顶行右 = 白");
        assert_eq!(&rgba[8..12], &[0, 0, 255, 255], "底行左 = 蓝");
        assert_eq!(&rgba[12..16], &[0, 255, 0, 255], "底行右 = 绿");
    }

    #[test]
    fn invalid_or_non_32bpp_ico_returns_none() {
        assert!(decode_ico_32bpp(&[]).is_none());
        assert!(decode_ico_32bpp(&[0, 0, 1, 0, 0, 0]).is_none());
    }
}
