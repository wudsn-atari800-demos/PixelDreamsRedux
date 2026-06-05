package com.wudsn.productions.atari800.demos.pixeldreamsredux;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

public final class SoundConverter {

	int BLOCK_SIZE = 0x4000;

	public static void main(String[] args) {
		SoundConverter soundConverter = new SoundConverter();
		int result = soundConverter.run(args);
		System.exit(result);
	}

	SoundConverter() {
	}

	public int run(String[] args) {
		if (args.length != 3) {
			System.err.println("ERROR: Invalid arguments. Use: <rawFile> <covoxFile> <pokeyFile>");
			return 1;
		}
		File inputFile = new File(args[0]);
		File covoxFile = new File(args[1]);
		File pokeyFile = new File(args[2]);
		int result = convertStep(inputFile, covoxFile, pokeyFile, "", 1);
		if (result == 0) {
			// Convert again with half the size / step 2
			result = convertStep(inputFile, covoxFile, pokeyFile, "-half", 14.0d/6.0d);
		}
		return result;
	}

	private File deriveFileName(File file, String suffix) {
		String filePath = file.getAbsolutePath();
		int index = filePath.lastIndexOf('.');
		File result = new File(filePath.substring(0, index ) + suffix + filePath.substring(index));
		return result;
	}

	private int convertStep(File inputFile, File covoxFile, File pokeyFile, String suffix, double stepSize) {
		covoxFile = deriveFileName(covoxFile, suffix);
		pokeyFile = deriveFileName(pokeyFile, suffix);
		return convert(inputFile, covoxFile, pokeyFile, stepSize);
	}

	private int convert(File inputFile, File covoxFile, File pokeyFile, double stepSize) {
		int length = (int) inputFile.length();
		int fixedLength = (length / BLOCK_SIZE) * BLOCK_SIZE;
		int resultLength= (int)(fixedLength/stepSize);
		System.out.println("Converting 0x" + Long.toHexString(fixedLength) + " of 0x" + Long.toHexString(length)
				+ " bytes in \"" + inputFile.getName() + "\" to "+ Long.toHexString(resultLength)+" bytes in \"" + covoxFile.getName() + "\" and \""
				+ pokeyFile.getName() + "\".");

		byte[] inputData = new byte[fixedLength];
		byte[] covoxData = new byte[resultLength];
		byte[] pokeyData = new byte[resultLength];

		InputStream inputStream = null;
		OutputStream covoxStream = null;
		OutputStream pokeyStream = null;
		try {

			inputStream = new FileInputStream(inputFile);
			covoxStream = new FileOutputStream(covoxFile);
			pokeyStream = new FileOutputStream(pokeyFile);
			if (inputStream.read(inputData, 0, fixedLength) != fixedLength) {
				throw new IOException("Length does not match");
			}
			convert(fixedLength, inputData, covoxData, pokeyData, stepSize);
			covoxStream.write(covoxData);
			pokeyStream.write(pokeyData);

		} catch (IOException e) {
			System.err.println("ERROR: I/O exception occurred.");
			e.printStackTrace(System.err);
			return 1;
		} finally {
			if (covoxStream != null) {
				try {
					covoxStream.close();
				} catch (IOException e) {
					// Ignore
				}
			}
			if (pokeyStream != null) {
				try {
					pokeyStream.close();
				} catch (IOException e) {
					// Ignore
				}
			}
			if (inputStream != null) {
				try {

					inputStream.close();
				} catch (IOException e) {
					// Ignore
				}
			}
		}
		System.out.println("Done.");
		return 0;
	}

	private void convert(int length, byte[] inputData, byte[] covoxData, byte[] pokeyData,double stepSize) {
		int min = Integer.MAX_VALUE;
		int max = Integer.MIN_VALUE;
		int offset = 1;
		for (int i = 0; i < length; i++) {
			int b = (inputData[i] + offset) & 0xff;
			if (b < min) {
				min = b;
			}
			if (b > max) {
				max = b;
			}
		}
		System.out.println("Input data min=" + min + ", max=" + max + ".");

		int j=0; 
		for (double i = 0; i<inputData.length && j < covoxData.length; i+=stepSize) {
			int b = (inputData[(int)i] + offset) & 0xff;

			int c = b;
			covoxData[j] = (byte) c;

			int p = ((b >>> 4) | 0x10);
			pokeyData[j] = (byte) p;
			
			j++;
		}
	}

}
